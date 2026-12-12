FC=nvfortran
FFLAGS=-cuda -Kieee -Mnofma -gpu=lineinfo
LDFLAGS=-llapack -lblas

.SUFFIXES:
.SUFFIXES: .f90 .f .cuf .o

# Codigo de GPU (CUDA Fortran) en gpu-hibrid/; el resto (CPU) en esta carpeta.
VPATH=gpu-hibrid

.f90.o:
	$(FC) $(FFLAGS) -c $<

.f.o:
	$(FC) $(FFLAGS) -c $<

.cuf.o:
	$(FC) $(FFLAGS) -c $<

OBJECTS=\
 mtipos.o\
 mrotaciones.o\
 mparametros.o\
 mlegendre.o\
 mangwavef.o\
 mrandom2.o\
 mrandom.o\
 msistref.o\
 mkp_heco.o\
 mhh_heocs.o\
 mvmolecula.o\
 mdensidades.o\
 mmcvpromedia.o\
 mvaziz.o\
 mtiempos.o\
 mlineal.o\
 mwavef.o\
 mdmcpromedia.o\
 mimagina.o\
 mconfiguraciones.o\
 mentradatos.o\
 mcuda_globals.o\
 mlegendre_gpu.o\
 md_uhex4.o\
 mder_wavefx.o\
 mder_wavefhe4.o\
 mder_wavefm.o\
 mderananum_split.o\
 mrota.o\
 mccuerpo.o\
 mVheheVphehe.o\
 mangle_scalar_vec.o\
 mHe_dihydrogen.o\
 mrand_gpu.o\
 mdmc2_pipeline.o\
 msync_gpu.o\
 msteps.o\
 mserie.o\
 mmontecarlo.o\
 mminimiza.o\
 bh_heh2m.o\
 modlegendre.o\
 pw_heocs.o\
 kpcoef.o\
 qmccluster.o\

qmccluster_pipeline: $(OBJECTS)
	$(FC) $(FFLAGS) -o $@ $(OBJECTS) $(LDFLAGS)

clean:
	rm -f *.o *.mod qmccluster_pipeline

mtipos.o: mtipos.f90
mrotaciones.o: mrotaciones.f90 mtipos.o
mparametros.o: mparametros.f90
mlegendre.o: mlegendre.f90
mangwavef.o: mangwavef.f90 mparametros.o mtipos.o mlegendre.o
mrandom2.o: mrandom2.f90
mrandom.o: mrandom.f90 mrandom2.o
msistref.o: msistref.f90 mparametros.o mtipos.o
mkp_heco.o: mkp_heco.f90
mhh_heocs.o: mhh_heocs.f90
mvmolecula.o: mvmolecula.f90 mhh_heocs.o mkp_heco.o
mdensidades.o: mdensidades.f90 msistref.o mparametros.o mtipos.o
mmcvpromedia.o: mmcvpromedia.f90 mtipos.o mdensidades.o
mvaziz.o: mvaziz.f90
mtiempos.o: mtiempos.f90
mlineal.o: mlineal.f90
mwavef.o: mwavef.f90 mparametros.o mtipos.o mangwavef.o mvaziz.o mvmolecula.o mrotaciones.o mlineal.o msistref.o mtiempos.o
mdmcpromedia.o: mdmcpromedia.f90 mtipos.o
mimagina.o: mimagina.f90 mtipos.o mlegendre.o
mconfiguraciones.o: mconfiguraciones.f90 mrandom.o
mentradatos.o: mentradatos.f90 mparametros.o mvaziz.o mhh_heocs.o mkp_heco.o mrandom.o
mcuda_globals.o: mcuda_globals.cuf
mlegendre_gpu.o: mlegendre_gpu.cuf
md_uhex4.o: md_uhex4.cuf mtipos.o mlegendre_gpu.o
mder_wavefx.o: mder_wavefx.cuf mtipos.o mcuda_globals.o md_uhex4.o
# der_wavefhe4_mod: maximo de 96 registros por hilo en la GPU. Sin este
# limite, exp/log dentro de wavef_derwavefhe4 suben k_derananum_he4_t a
# 132 registros, caben menos walkers a la vez y el grafo va ~14% mas lento.
# Con 96: mismos resultados bit a bit y sin uso de memoria local.
mder_wavefhe4.o: mder_wavefhe4.cuf mtipos.o mcuda_globals.o
	$(FC) $(FFLAGS) -gpu=maxregcount:96 -c $<
mder_wavefm.o: mder_wavefm.cuf mtipos.o mder_wavefx.o
mderananum_split.o: mderananum_split.cuf mtipos.o mder_wavefhe4.o mder_wavefx.o mder_wavefm.o mcuda_globals.o
mrota.o: mrota.cuf mtipos.o
mccuerpo.o: mccuerpo.cuf mtipos.o mcuda_globals.o
mVheheVphehe.o: mVheheVphehe.cuf
mangle_scalar_vec.o: mangle_scalar_vec.cuf
mHe_dihydrogen.o: mHe_dihydrogen.f mVheheVphehe.o mangle_scalar_vec.o
mrand_gpu.o: mrand_gpu.cuf
mdmc2_pipeline.o: mdmc2_pipeline.cuf mtipos.o mrota.o mrand_gpu.o mder_wavefx.o mderananum_split.o mcuda_globals.o md_uhex4.o mccuerpo.o mHe_dihydrogen.o mdensidades.o
msync_gpu.o: msync_gpu.cuf mparametros.o mcuda_globals.o md_uhex4.o mder_wavefhe4.o mder_wavefm.o
msteps.o: msteps.f90 mparametros.o mtipos.o mrandom.o mwavef.o mrotaciones.o mmcvpromedia.o mrand_gpu.o msync_gpu.o mdmc2_pipeline.o mtiempos.o
mserie.o: mserie.f90 mtipos.o mrandom.o mrandom2.o mvaziz.o mvmolecula.o mparametros.o
mmontecarlo.o: mmontecarlo.f90 mparametros.o mconfiguraciones.o mtipos.o msteps.o mdmc2_pipeline.o mwavef.o msistref.o mkp_heco.o mdensidades.o mimagina.o mmcvpromedia.o mdmcpromedia.o mrandom.o mserie.o mtiempos.o
mminimiza.o: mminimiza.f90 mparametros.o mmontecarlo.o mentradatos.o mserie.o
bh_heh2m.o: bh_heh2m.f
modlegendre.o: modlegendre.f
pw_heocs.o: pw_heocs.f
kpcoef.o: kpcoef.f
qmccluster.o: qmccluster.f90 mentradatos.o mmontecarlo.o mminimiza.o mparametros.o mserie.o
