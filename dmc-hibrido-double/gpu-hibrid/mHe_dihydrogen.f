! Potencial He-He y He-impureza de opot=4 (He-H2+, Breton et al.) para la GPU.
      module mHe_dihydrogen
      contains

! Funcion de amortiguamiento de Tang-Toennies de orden 6: 1 - exp(-x)*sum(x**k/k!, k=0..6).
      attributes(host,device) FUNCTION FN1(XDUMM)
      IMPLICIT NONE
      DOUBLE PRECISION FN1, XDUMM, F00X
      DOUBLE PRECISION, PARAMETER :: inv6=1.d0/6.d0, inv24=1.d0/24.d0
      DOUBLE PRECISION, PARAMETER :: inv120=1.d0/120.d0, inv720=1.d0/720.d0
      F00X=exp(-XDUMM)
      FN1=(1.d0-F00X)
      FN1=FN1+(-F00X*XDUMM)
      FN1=FN1+(-F00X*XDUMM**2/2.d0)
      FN1=FN1+(-F00X*XDUMM**3*inv6)
      FN1=FN1+(-F00X*XDUMM**4*inv24)
      FN1=FN1+(-F00X*XDUMM**5*inv120)
      FN1=FN1+(-F00X*XDUMM**6*inv720)
      END FUNCTION FN1

! Funcion de amortiguamiento de Tang-Toennies de orden 2: 1 - exp(-x)*sum(x**k/k!, k=0..2).
      attributes(host,device) FUNCTION FN2(XDUMM)
      IMPLICIT NONE
      DOUBLE PRECISION FN2, XDUMM, F00X
      F00X=exp(-XDUMM)
      FN2=(1.d0-F00X)
      FN2=FN2+(-F00X*XDUMM)
      FN2=FN2+(-F00X*XDUMM**2/2.d0)
      END FUNCTION FN2

! Suma los n elementos de arr por parejas (en arbol).
      attributes(host,device) FUNCTION treesum(arr, n)
      IMPLICIT NONE
      INCLUDE 'param_atoms_bh.h'
      INTEGER n, m, half, i
      DOUBLE PRECISION treesum, arr(n), work(2*natms)
       DO i=1,n
         work(i)=arr(i)
       ENDDO
       m=n
       DO WHILE (m.GT.1)
         half=m/2
         DO i=1,half
           work(i)=work(2*i-1)+work(2*i)
         ENDDO
         IF (MOD(m,2).EQ.1) THEN
           work(half+1)=work(m)
           half=half+1
         END IF
         m=half
       END DO
       treesum=work(1)
      END FUNCTION treesum

! Suma los n elementos de arr con compensacion de Kahan.
      attributes(host,device) FUNCTION kahansum(arr, n)
      IMPLICIT NONE
      INTEGER n, i
      DOUBLE PRECISION kahansum, arr(n), c_k, y_k, t_k
       kahansum=0.d0
       c_k=0.d0
       DO i=1,n
         y_k=arr(i)-c_k
         t_k=kahansum+y_k
         c_k=(t_k-kahansum)-y_k
         kahansum=t_k
       ENDDO
      END FUNCTION kahansum

! Energia He-He: suma de V_and_Vp_hehe sobre todas las parejas de He, en meV.
      attributes(device) SUBROUTINE He_dihydrogen_hehe(N, X, ENERGY1)
      use mVheheVphehe, only: V_and_Vp_hehe
      IMPLICIT NONE
      INCLUDE 'param_atoms_bh.h'
      INTEGER N, J1, J2
      DOUBLE PRECISION X(3*N), ENERGY1, R2, R, v_tmp, vp_tmp
      ENERGY1=0.d0
      DO J1=1,N-1
        DO J2=J1+1,N
          R2=(X(3*(J1-1)+1)-X(3*(J2-1)+1))**2
     1             +(X(3*(J1-1)+2)-X(3*(J2-1)+2))**2
     2             +(X(3*(J1-1)+3)-X(3*(J2-1)+3))**2
          R2=DSQRT(R2)
          R=R2
          call V_and_Vp_hehe(R, v_tmp, vp_tmp)
          ENERGY1=ENERGY1+v_tmp
         ENDDO
      ENDDO
      ENERGY1=ENERGY1*conve3
      END SUBROUTINE He_dihydrogen_hehe

! Energia He-impureza de repulsion y dispersion C6 amortiguada, segun el angulo con el eje de la molecula.
      attributes(device) SUBROUTINE He_dihydrogen_dispersion(N, orHH,
     &                          X, ENERGY2)
      use mangle_scalar_vec, only: angle, scalar_product, vec_norm
      IMPLICIT NONE
      INCLUDE 'param_atoms_bh.h'
      INTEGER N, J1
      LOGICAL, PARAMETER :: GTEST = .false.
      DOUBLE PRECISION X(3*N), ENERGY2,
     &     orHH(3,nHH),
     &     r_RGTH(3), rvec(3), ror, fi,
     &     drrdx(3),dthetadx(3),dfidx(3),
     &     atheta,btheta,c6theta,rnorm,onorm,theta,
     &     e2terms(2*natms)
      DOUBLE PRECISION coslog,cos2,cos4,cos6
      DOUBLE PRECISION sinlog,sin2,sin4,sin6
      DOUBLE PRECISION normlog,norm6
      DOUBLE PRECISION eterm1,eterm2
      LOGICAL USE_TREESUM
      PARAMETER (USE_TREESUM=.TRUE.)
      DO J1=1,N
       r_RGTH(1)=X(3*(J1-1)+1)
       r_RGTH(2)=X(3*(J1-1)+2)
       r_RGTH(3)=X(3*(J1-1)+3)
       rvec(:)=r_RGTH(:)
       call vec_norm(rvec,rnorm)
       call vec_norm(orHH(:,1),onorm)
       call angle (rvec,orHH(:,1),theta)
       call scalar_product(rvec,orHH(:,1),ror)
       fi=ror/(rnorm*onorm)
       drrdx(:)=rvec(:)/rnorm
       dfidx(:)=(orHH(:,1)*rnorm*onorm-ror*onorm*drrdx(:))
     &         /(rnorm*onorm)**2
       IF (fi.eq.1.d0) THEN
        dthetadx(:)=-dfidx(:)
       ELSE IF (fi.eq.-1.d0) THEN
        dthetadx(:)=dfidx(:)
       ELSE
        dthetadx(:)=-dfidx(:)/dsqrt(1.d0-fi**2)
       END IF
       coslog = log(abs(cos(theta)))
       cos2=exp(2.0d0*coslog)
       cos4=exp(4.0d0*coslog)
       cos6=exp(6.0d0*coslog)
       sinlog = log(abs(sin(theta)))
       sin2=exp(2.0d0*sinlog)
       sin4=exp(4.0d0*sinlog)
       sin6=exp(6.0d0*sinlog)
       normlog = log(rnorm)
       norm6=exp(6.0d0*normlog)
       atheta=a1*cos2
       atheta=atheta+a2*cos4
       atheta=atheta+a3*cos6
       btheta=b0
       btheta=btheta+b1*cos2
       btheta=btheta+b2*cos4
       btheta=btheta+b3*cos6
       c6theta=c60
       c6theta=c6theta+c61*sin2
       c6theta=c6theta+c62*sin4
       c6theta=c6theta+c63*sin6
       eterm1=a0*exp(atheta-rnorm*btheta)
       eterm2=FN1(rnorm*btheta)*c6theta/norm6
       e2terms(2*J1-1)=eterm1
       e2terms(2*J1)=-eterm2
      END DO
      IF (USE_TREESUM) THEN
        ENERGY2=treesum(e2terms,2*N)
      ELSE
        ENERGY2=kahansum(e2terms,2*N)
      END IF
      END SUBROUTINE He_dihydrogen_dispersion

! Energia He-impureza de induccion: polarizacion de cada He por las cargas de la molecula.
      attributes(device) SUBROUTINE He_dihydrogen_induccion(N, r_dih,
     &                          orHH, X, ENERGY3)
      use mangle_scalar_vec, only: angle, scalar_product, vec_norm
      IMPLICIT NONE
      INCLUDE 'param_atoms_bh.h'
      INTEGER N, J1
      LOGICAL, PARAMETER :: GTEST = .false.
      DOUBLE PRECISION X(3*N), ENERGY3,
     &     r_RGTH(3), rvec(3), ror, fi,
     &     drrdx(3),dthetadx(3),dfidx(3),
     &     r_dih(3,ndih),orHH(3,nHH),
     &     cte,alpha,q,q0,
     &     Ex0,Ey0,Ez0,rh1,rh2,r0,
     &     atheta,btheta,rnorm,onorm,theta,
     &     drh1dx,drh1dy,drh1dz,drh2dx,drh2dy,drh2dz,dr0dx,dr0dy,dr0dz
      DOUBLE PRECISION coslog,cos2,cos4,cos6
      DOUBLE PRECISION inv_rh1, inv_rh2, inv_r0
      DOUBLE PRECISION inv_rh1_3, inv_rh2_3, inv_r0_3
      ENERGY3=0.d0
      cte=14393.894d0
      alpha=1.38d0*(0.5291772d0)**3
      q=0.7435d0
      q0=2.d0*q-1.d0
      DO J1=1,N
       r_RGTH(1)=X(3*(J1-1)+1)
       r_RGTH(2)=X(3*(J1-1)+2)
       r_RGTH(3)=X(3*(J1-1)+3)
       rvec(:)=r_RGTH(:)
       call vec_norm(rvec,rnorm)
       call vec_norm(orHH(:,1),onorm)
       call angle (rvec,orHH(:,1),theta)
       call scalar_product(rvec,orHH(:,1),ror)
       fi=ror/(rnorm*onorm)
       drrdx(:)=rvec(:)/rnorm
       dfidx(:)=(orHH(:,1)*rnorm*onorm-ror*onorm*drrdx(:))
     &         /(rnorm*onorm)**2
       IF (fi.eq.1.d0) THEN
        dthetadx(:)=-dfidx(:)
       ELSE IF (fi.eq.-1.d0) THEN
        dthetadx(:)=dfidx(:)
       ELSE
        dthetadx(:)=-dfidx(:)/dsqrt(1.d0-fi**2)
       END IF
       coslog = log(abs(cos(theta)))
       cos2=exp(2.0d0*coslog)
       cos4=exp(4.0d0*coslog)
       cos6=exp(6.0d0*coslog)
       atheta=a1*cos2
       atheta=atheta+a2*cos4
       atheta=atheta+a3*cos6
       btheta=b0
       btheta=btheta+b1*cos2
       btheta=btheta+b2*cos4
       btheta=btheta+b3*cos6
       rh1=(X(3*(J1-1)+1)-r_dih(1,1))**2+(X(3*(J1-1)+2)-r_dih(2,1))**2+
     &     (X(3*(J1-1)+3)-r_dih(3,1))**2
       rh1=DSQRT(rh1)
       rh2=(X(3*(J1-1)+1)-r_dih(1,2))**2+(X(3*(J1-1)+2)-r_dih(2,2))**2+
     &     (X(3*(J1-1)+3)-r_dih(3,2))**2
       rh2=DSQRT(rh2)
       r0=(X(3*(J1-1)+1))**2+(X(3*(J1-1)+2))**2+
     &    (X(3*(J1-1)+3))**2
       r0=DSQRT(r0)
       drh1dx=(X(3*(J1-1)+1)-r_dih(1,1))/rh1
       drh1dy=(X(3*(J1-1)+2)-r_dih(2,1))/rh1
       drh1dz=(X(3*(J1-1)+3)-r_dih(3,1))/rh1
       drh2dx=(X(3*(J1-1)+1)-r_dih(1,2))/rh2
       drh2dy=(X(3*(J1-1)+2)-r_dih(2,2))/rh2
       drh2dz=(X(3*(J1-1)+3)-r_dih(3,2))/rh2
       dr0dx=X(3*(J1-1)+1)/r0
       dr0dy=X(3*(J1-1)+2)/r0
       dr0dz=X(3*(J1-1)+3)/r0
       inv_rh1=1.d0/rh1
       inv_rh2=1.d0/rh2
       inv_r0=1.d0/r0
       inv_rh1_3=inv_rh1*inv_rh1*inv_rh1
       inv_rh2_3=inv_rh2*inv_rh2*inv_rh2
       inv_r0_3=inv_r0*inv_r0*inv_r0
       Ex0=q*FN2(btheta*rh1)*(X(3*(J1-1)+1)-r_dih(1,1))*inv_rh1_3
       Ex0=Ex0+q*FN2(btheta*rh2)*(X(3*(J1-1)+1)-r_dih(1,2))*inv_rh2_3
       Ex0=Ex0-q0*FN2(btheta*r0)*(X(3*(J1-1)+1))*inv_r0_3
       Ey0=q*FN2(btheta*rh1)*(X(3*(J1-1)+2)-r_dih(2,1))*inv_rh1_3
       Ey0=Ey0+q*FN2(btheta*rh2)*(X(3*(J1-1)+2)-r_dih(2,2))*inv_rh2_3
       Ey0=Ey0-q0*FN2(btheta*r0)*(X(3*(J1-1)+2))*inv_r0_3
       Ez0=q*FN2(btheta*rh1)*(X(3*(J1-1)+3)-r_dih(3,1))*inv_rh1_3
       Ez0=Ez0+q*FN2(btheta*rh2)*(X(3*(J1-1)+3)-r_dih(3,2))*inv_rh2_3
       Ez0=Ez0-q0*FN2(btheta*r0)*(X(3*(J1-1)+3))*inv_r0_3
       ENERGY3=ENERGY3+Ex0*Ex0
       ENERGY3=ENERGY3+Ey0*Ey0
       ENERGY3=ENERGY3+Ez0*Ez0
      END DO
      ENERGY3=-0.5d0*alpha*cte*ENERGY3
      END SUBROUTINE He_dihydrogen_induccion
      end module mHe_dihydrogen
