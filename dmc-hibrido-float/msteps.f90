module msteps

 use mparametros
 use mtipos
 use mrandom
 use mwavef
 use mrotaciones
 use mmcvpromedia
 use mrand_gpu, only: k_split_seeds, rand1p_gpu
 use msync_gpu, only: sincroniza_constantes_gpu, sincroniza_etrial_gpu
 use cudafor
 use mdmc2_pipeline, only: inicializa_pipeline, lanza_pipeline,       &
&                           atom_p, sprop_p,                          &
&                           wf_p,                                     &
&                           kin_p, eimp_p, erot_p, pot_p, ene_p,      &
&                           dwf_p, dphi_p, irn_p, nsons_p
 use mtiempos, only: i8t, tiempos_tic, tiempos_toc, tiempos_reset,          &
&                     tiempos_escribe4,                                     &
&                     t_hpsi, t_rota, t_random, t_dmc2call, t_pasodmc_body, &
&                     t_total4,                                            &
&                     t_sync7, t_pack7, t_h2d7, t_kernel7, t_d2h7,          &
&                     t_unpack7, t_repart7, t_pasodmc_gpu_pipeline_body

 implicit none
 integer, private, parameter :: i4=selected_int_kind(9)
 integer, private, parameter :: i8=selected_int_kind(15)
 integer, private, parameter :: r8=selected_real_kind(15,9)

contains

 subroutine pasodmc(nwpaso,egrow,wsim)
  integer(kind=i4), intent (inout) :: nwpaso
  real(kind=r8), intent (out) :: egrow
  type(walker), intent (inout) :: wsim(2*nwalkers)
  real(kind=r8) :: nwnew,nwold
  integer(kind=i4) :: nwfin,nwrep
  integer(kind=i4) :: nsons
  integer(kind=i4) :: iwalker,isons
  integer(kind=i4), save :: ivez=0
  real(kind=r8), save :: segrow=0.0_r8
  integer(kind=i8t) :: tt0body

   call tiempos_tic(tt0body)

   nwfin=0
   nwrep=0
   do iwalker=1,nwpaso
     block
       integer(kind=i8t) :: tt0
       call tiempos_tic(tt0)
       call dmc2(wsim(iwalker),nsons)
       t_dmc2call=t_dmc2call+tiempos_toc(tt0)
     end block
     if(nsons.gt.0) then
       nwfin=nwfin+1
       wsim(nwfin)=wsim(iwalker)
       do isons=2,nsons
         nwrep=nwrep+1
         if(nwpaso+nwrep.le.2*nwalkers) then
           wsim(nwpaso+nwrep)=wsim(iwalker)
         endif
       enddo
     endif
   enddo

   do iwalker=1,nwrep
     if(nwfin+1.gt.2*nwalkers) exit
     if(nwpaso+iwalker.gt.2*nwalkers) exit
     nwfin=nwfin+1
     wsim(nwfin)=wsim(nwpaso+iwalker)
   enddo

   nwnew=nwfin
   nwold=nwpaso
   egrow=etrial-log(nwnew/nwold)/dtau
   ivez=ivez+1
   segrow=segrow+egrow
   if(ivez.eq.ncetrial) then
     etrial=0.50_r8*(etrial+segrow/ncetrial)
     ivez=0
     segrow=0.0_r8
   endif

   nwpaso=nwfin

   t_pasodmc_body=t_pasodmc_body+tiempos_toc(tt0body)

 end subroutine pasodmc

! Un paso DMC: sube los walkers a la GPU, lanza el grafo, los baja y reparte la poblacion.
 subroutine pasodmc_gpu_pipeline(nwpaso,egrow,wsim)
  integer(kind=i4), intent (inout) :: nwpaso
  real(kind=r8), intent (out) :: egrow
  type(walker), intent (inout) :: wsim(2*nwalkers)
  real(kind=r8) :: nwnew,nwold
  integer(kind=i4) :: nwfin,nwrep
  integer(kind=i4) :: iwalker,isons,iatom
  integer(kind=i4) :: idecorrela
  real(kind=r8) :: rn_decorrela
  integer(kind=i4), save :: ivez=0
  real(kind=r8), save :: segrow=0.0_r8
  integer(kind=i8), save, allocatable :: irn_walkers(:)
  logical, save :: iniciado=.false.
  integer(kind=i8) :: irnmaster
  integer(kind=i4) :: threads, blocks
  integer(kind=i8t) :: tt0, tt0body

  type(vec3) :: atom_h(nwpaso,natom), sprop_h(nwpaso,3)
  real(kind=r8) :: wf_h(nwpaso)
  real(kind=r8) :: kin_h(nwpaso), eimp_h(nwpaso), erot_h(nwpaso), pot_h(nwpaso), ene_h(nwpaso)
  type(vec3) :: dwf_h(nwpaso,natom)
  real(kind=r8) :: dphi_h(nwpaso,2)
  integer(kind=i4) :: nsons(nwpaso)

  type(vec3), save, allocatable :: dump_atom(:,:), dump_sprop(:,:), dump_dwf(:,:)
  real(kind=r8), save, allocatable :: dump_hb2m(:,:), dump_b(:), dump_dphi(:,:)
  real(kind=r8), save, allocatable :: dump_wf(:), dump_wfhe4(:), dump_wfhe3(:), dump_wfm(:), dump_wfx(:)
  real(kind=r8), save, allocatable :: dump_kin(:), dump_eimp(:), dump_erot(:), dump_pot(:), dump_ene(:)
  integer(kind=i8), save, allocatable :: dump_irn(:)
  integer(kind=i4), save :: dump_nwpaso
  logical, save :: volcado_hecho = .false.
  integer(kind=i4) :: uvolcado

   call tiempos_tic(tt0body)

   call tiempos_tic(tt0)
   call sincroniza_etrial_gpu
   t_sync7=t_sync7+tiempos_toc(tt0)

   if (.not.iniciado) then
     call sincroniza_constantes_gpu
     allocate(irn_walkers(2*nwalkers))
     block
       integer(kind=i8), device :: irn_walkers_d(2*nwalkers)
       call sacasemilla(irnmaster)
       threads = 32
       blocks = (2*nwalkers + threads - 1) / threads
       call k_split_seeds<<<blocks,threads>>>(2*nwalkers, irnmaster, irn_walkers_d)
       irn_walkers = irn_walkers_d
     end block
     call inicializa_pipeline(2*nwalkers)
     iniciado = .true.
   endif

   call tiempos_tic(tt0)
   do iwalker = 1, nwpaso
     do iatom = 1, natom
       atom_h(iwalker,iatom) = wsim(iwalker)%atom(iatom)
       dwf_h(iwalker,iatom)  = wsim(iwalker)%dwf(iatom)
     enddo
     sprop_h(iwalker,:) = wsim(iwalker)%sprop(:)
     wf_h(iwalker)      = real(wsim(iwalker)%lw%wf,r8)
     kin_h(iwalker)     = wsim(iwalker)%lw%kin
     pot_h(iwalker)     = wsim(iwalker)%lw%pot
     ene_h(iwalker)     = wsim(iwalker)%lw%ene
     dphi_h(iwalker,:)  = wsim(iwalker)%dphi
   enddo
   t_pack7=t_pack7+tiempos_toc(tt0)

   call tiempos_tic(tt0)
   atom_p(1:nwpaso,:) = atom_h; sprop_p(1:nwpaso,:) = sprop_h
   wf_p(1:nwpaso) = wf_h
   ene_p(1:nwpaso) = ene_h
   dwf_p(1:nwpaso,:) = dwf_h; dphi_p(1:nwpaso,:) = dphi_h
   irn_p(1:nwpaso) = irn_walkers(1:nwpaso)
   t_h2d7=t_h2d7+tiempos_toc(tt0)

   if (.not. volcado_hecho) then
     if (allocated(dump_atom)) deallocate(dump_atom, dump_sprop, dump_hb2m, dump_b, &
         dump_wf, dump_wfhe4, dump_wfhe3, dump_wfm, dump_wfx, &
         dump_kin, dump_eimp, dump_erot, dump_pot, dump_ene, &
         dump_dwf, dump_dphi, dump_irn)
     allocate(dump_atom(nwpaso,natom), dump_sprop(nwpaso,3), dump_hb2m(nwpaso,natom), dump_b(nwpaso), &
         dump_wf(nwpaso), dump_wfhe4(nwpaso), dump_wfhe3(nwpaso), dump_wfm(nwpaso), dump_wfx(nwpaso), &
         dump_kin(nwpaso), dump_eimp(nwpaso), dump_erot(nwpaso), dump_pot(nwpaso), dump_ene(nwpaso), &
         dump_dwf(nwpaso,natom), dump_dphi(nwpaso,2), dump_irn(nwpaso))
     dump_atom = atom_h; dump_sprop = sprop_h
     dump_wf = wf_h
     dump_kin = kin_h; dump_pot = pot_h; dump_ene = ene_h
     dump_dwf = dwf_h; dump_dphi = dphi_h; dump_irn = irn_walkers(1:nwpaso)
     dump_nwpaso = nwpaso
     do iwalker = 1, nwpaso
       dump_hb2m(iwalker,:) = wsim(iwalker)%hb2m(:)
       dump_b(iwalker)      = wsim(iwalker)%b
       dump_wfhe4(iwalker)  = real(wsim(iwalker)%lw%wfhe4,r8)
       dump_wfhe3(iwalker)  = real(wsim(iwalker)%lw%wfhe3,r8)
       dump_wfm(iwalker)    = real(wsim(iwalker)%lw%wfm,r8)
       dump_wfx(iwalker)    = real(wsim(iwalker)%lw%wfx,r8)
       dump_eimp(iwalker)   = wsim(iwalker)%lw%eimp
       dump_erot(iwalker)   = wsim(iwalker)%lw%erot
     enddo
   endif

   call tiempos_tic(tt0)
   call lanza_pipeline(nwpaso)
   t_kernel7=t_kernel7+tiempos_toc(tt0)

   call tiempos_tic(tt0)
   atom_h = atom_p(1:nwpaso,:); sprop_h = sprop_p(1:nwpaso,:)
   wf_h = wf_p(1:nwpaso)
   kin_h = kin_p(1:nwpaso); eimp_h = eimp_p(1:nwpaso); erot_h = erot_p(1:nwpaso)
   pot_h = pot_p(1:nwpaso); ene_h = ene_p(1:nwpaso)
   dwf_h = dwf_p(1:nwpaso,:); dphi_h = dphi_p(1:nwpaso,:)
   nsons = nsons_p(1:nwpaso)
   irn_walkers(1:nwpaso) = irn_p(1:nwpaso)
   t_d2h7=t_d2h7+tiempos_toc(tt0)

   call tiempos_tic(tt0)
   do iwalker = 1, nwpaso
     do iatom = 1, natom
       wsim(iwalker)%atom(iatom) = atom_h(iwalker,iatom)
       wsim(iwalker)%dwf(iatom)  = dwf_h(iwalker,iatom)
     enddo
     wsim(iwalker)%sprop(:)    = sprop_h(iwalker,:)
     wsim(iwalker)%lw%wf       = wf_h(iwalker)
     wsim(iwalker)%lw%kin      = kin_h(iwalker)
     wsim(iwalker)%lw%eimp     = eimp_h(iwalker)
     wsim(iwalker)%lw%erot     = erot_h(iwalker)
     wsim(iwalker)%lw%pot      = pot_h(iwalker)
     wsim(iwalker)%lw%ene      = ene_h(iwalker)
     wsim(iwalker)%dphi        = dphi_h(iwalker,:)
   enddo
   t_unpack7=t_unpack7+tiempos_toc(tt0)

   call tiempos_tic(tt0)
   nwfin=0
   nwrep=0
   do iwalker=1,nwpaso
     if(nsons(iwalker).gt.0) then
       nwfin=nwfin+1
       wsim(nwfin)=wsim(iwalker)
       irn_walkers(nwfin)=irn_walkers(iwalker)
       do isons=2,nsons(iwalker)
         nwrep=nwrep+1
         if(nwpaso+nwrep.le.2*nwalkers) then
           wsim(nwpaso+nwrep)=wsim(iwalker)
           irn_walkers(nwpaso+nwrep)=irn_walkers(iwalker)
           do idecorrela=1,isons-1
             call rand1p_gpu(rn_decorrela, irn_walkers(nwpaso+nwrep))
           enddo
         endif
       enddo
     endif
   enddo

   do iwalker=1,nwrep
     if(nwfin+1.gt.2*nwalkers) exit
     if(nwpaso+iwalker.gt.2*nwalkers) exit
     nwfin=nwfin+1
     wsim(nwfin)=wsim(nwpaso+iwalker)
     irn_walkers(nwfin)=irn_walkers(nwpaso+iwalker)
   enddo

   if (nwfin .eq. 0) then
     write(*,'(a,i0)') 'ERROR pasodmc_gpu_pipeline: colapso de poblacion (nwfin=0) partiendo de nwpaso=', nwpaso
     write(*,*) 'Todos los walkers murieron en este paso DMC (nsons=0 para todos).'
     write(*,*) 'Deteniendo aqui en vez de propagar NaN/Inf en silencio (log(0) en el calculo de egrow).'
     if (.not. volcado_hecho) then
       open(newunit=uvolcado, file='snapshot_colapso.dat', form='unformatted', &
            access='sequential', status='replace', action='write')
       write(uvolcado) dump_nwpaso, natom, ncmtras, dtau, etrial
       write(uvolcado) dump_atom, dump_sprop, dump_hb2m, dump_b
       write(uvolcado) dump_wf, dump_wfhe4, dump_wfhe3, dump_wfm, dump_wfx
       write(uvolcado) dump_kin, dump_eimp, dump_erot, dump_pot, dump_ene
       write(uvolcado) dump_dwf, dump_dphi, dump_irn
       close(uvolcado)
       volcado_hecho = .true.
       write(*,'(a,i0,a)') 'Volcado forense escrito en snapshot_colapso.dat (', dump_nwpaso, ' walkers, estado de entrada al paso que colapsa).'
     endif
     stop 1
   endif

   nwnew=nwfin
   nwold=nwpaso
   egrow=etrial-log(nwnew/nwold)/dtau
   ivez=ivez+1
   segrow=segrow+egrow
   if(ivez.eq.ncetrial) then
     etrial=0.50_r8*(etrial+segrow/ncetrial)
     ivez=0
     segrow=0.0_r8
   endif

   nwpaso=nwfin
   t_repart7=t_repart7+tiempos_toc(tt0)

   t_pasodmc_gpu_pipeline_body=t_pasodmc_gpu_pipeline_body+tiempos_toc(tt0body)

 end subroutine pasodmc_gpu_pipeline

 subroutine dmc2(w1,nsons)
  type(walker), intent (inout) :: w1
  integer(kind=i4), intent (out) :: nsons
  type(vec3) :: rtemp
  real(kind=r8) :: phix1,phiy,phix2
  real(kind=r8) :: gvar3(3)
  real(kind=r8) :: eold,wfold
  real(kind=r8) :: wftest
  real(kind=r8) :: gb
  integer(kind=i4) :: iatom
  integer(kind=i4) :: supold,sdwold

  integer(kind=i8t) :: tt0

   nsons=0

   eold=w1%lw%ene
   wfold=w1%lw%wf
   supold=w1%lw%signoup
   sdwold=w1%lw%signodw

   do iatom=1,ncmtras
     call tiempos_tic(tt0)
     call gauss3(gvar3)
     t_random=t_random+tiempos_toc(tt0)
     rtemp%comp(:)=w1%sigma1(iatom)*gvar3(:)
     rtemp=rtemp+0.50_r8*w1%sigma2(iatom)*w1%dwf(iatom)
     w1%atom(iatom)=w1%atom(iatom)+rtemp
   enddo
   if(rotamol) then
     call tiempos_tic(tt0)
     call gauss3(gvar3)
     t_random=t_random+tiempos_toc(tt0)
     phix1=w1%sig1hrot*gvar3(1)+0.50_r8*w1%sig2hrot*w1%dphi(1)
     phiy= w1%sig1rot*gvar3(2) +0.50_r8*w1%sig2rot*w1%dphi(2)
     phix2=w1%sig1hrot*gvar3(3)+0.50_r8*w1%sig2hrot*w1%dphi(1)
     call tiempos_tic(tt0)
     call rota(1,phix1,w1%sprop)
     call rota(2,phiy,w1%sprop)
     call rota(1,phix2,w1%sprop)
     t_rota=t_rota+tiempos_toc(tt0)
   endif
   call tiempos_tic(tt0)
   call hpsi(w1)
   t_hpsi=t_hpsi+tiempos_toc(tt0)
   if(supold.ne.w1%lw%signoup)  return
   if(sdwold.ne.w1%lw%signodw)  return
   wftest=(w1%lw%wf/wfold)**2
   if(wftest.lt.ratio) return

   do iatom=1,ncmtras
     rtemp=0.50_r8*w1%sigma2(iatom)*w1%dwf(iatom)
     w1%atom(iatom)=w1%atom(iatom)+rtemp
   enddo
   if(rotamol) then
     phix1= 0.50_r8*w1%sig2hrot*w1%dphi(1)
     phiy=  0.50_r8*w1%sig2rot*w1%dphi(2)
     phix2= 0.50_r8*w1%sig2hrot*w1%dphi(1)
     call tiempos_tic(tt0)
     call rota(1,phix1,w1%sprop)
     call rota(2,phiy,w1%sprop)
     call rota(1,phix2,w1%sprop)
     t_rota=t_rota+tiempos_toc(tt0)
   endif
   call tiempos_tic(tt0)
   call hpsi(w1)
   t_hpsi=t_hpsi+tiempos_toc(tt0)
   if(supold.ne.w1%lw%signoup)  return
   if(sdwold.ne.w1%lw%signodw)  return
   wftest=(w1%lw%wf/wfold)**2
   if(wftest.lt.ratio) return

   gb=exp(-(0.50_r8*(eold+w1%lw%ene)-etrial)*dtau)
   call tiempos_tic(tt0)
   nsons=int(gb+rn1())
   t_random=t_random+tiempos_toc(tt0)

   if(nsons.gt.10) nsons=0

 end subroutine dmc2

 subroutine pasomet(w1)
  type(walker), intent (inout) :: w1
  type(vec3) :: rtemp,etemp(3)
  type(vloc) :: ltemp
  real(kind=r8) :: rn3(3),rn
  real(kind=r8) :: cowf,prob
  real(kind=r8) :: phi
  real(kind=r8) :: wfxo
  integer (kind=i4) :: ipasodc
  integer (kind=i4) :: iatom,ic

   do ipasodc=1,npasosdc
     do iatom=1,ncmtras
       rtemp=w1%atom(iatom)
       ltemp=w1%lw
       call randv3(rn3)
       w1%atom(iatom)%comp(:)=rtemp%comp(:)+w1%delta(iatom)*(rn3(:)-0.50_r8)
       call iwavef(iatom,rtemp,w1,cowf)
!      prob=(w1%lw%wf/ltemp%wf)**2
       prob=cowf**2
       pmcvtot=pmcvtot+1.0_r8
       if(iatom.le.nhe4) then
         pmcvtothe4=pmcvtothe4+1.0_r8
       elseif(iatom.le.ngatom) then
         pmcvtothe3=pmcvtothe3+1.0_r8
       else
         pmcvtotx=pmcvtotx+1.0_r8
       endif
       if(prob.gt.rn1()) then
         pmcvacep=pmcvacep+1.0_r8
         if(iatom.le.nhe4) then
           pmcvacephe4=pmcvacephe4+1.0_r8
         elseif(iatom.le.ngatom) then
           pmcvacephe3=pmcvacephe3+1.0_r8
         else
           pmcvacepx=pmcvacepx+1.0_r8
         endif
       else
         w1%atom(iatom)=rtemp
         w1%lw=ltemp
       endif
     enddo
     if(rotamol) then
       do ic=1,2
         wfxo=w1%lw%wfx
         etemp(:)=w1%sprop(:)
         phi=w1%dangle*(rn1()-0.50_r8)
         call rota(ic,phi,w1%sprop)
         call ewavefx(etemp(3),w1,cowf)
!        prob=(w1%lw%wfx/wfxo)**2
         prob=cowf**2
         pmcvtot=pmcvtot+1.0_r8
         pmcvtotrot=pmcvtotrot+1.0_r8
         if(prob.gt.rn1()) then
           pmcvacep=pmcvacep+1.0_r8
           pmcvaceprot=pmcvaceprot+1.0_r8
!          w1%lw%wf=w1%lw%wf*(w1%lw%wfx/wfxo)
           w1%lw%wf=w1%lw%wf*cowf
         else
           w1%sprop(:)=etemp(:)
           w1%lw%wfx=wfxo
         endif
       enddo
     endif
   enddo

 end subroutine pasomet

end module msteps
