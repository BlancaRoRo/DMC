V34 :0x24 msteps
10 msteps.f90 S624 0
12/12/2026  15:14:33
use mrandom2 public 0 indirect
use mrandom public 0 direct
use mlegendre public 0 indirect
use mangwavef public 0 indirect
use mvaziz public 0 indirect
use mhh_heocs public 0 indirect
use mkp_heco public 0 indirect
use mvmolecula public 0 indirect
use mlineal public 0 indirect
use mwavef public 0 direct
use mrotaciones public 0 direct
use mtipos public 0 direct
use mparametros public 0 direct
use msistref public 0 indirect
use mdensidades public 0 indirect
use mmcvpromedia public 0 direct
use iso_c_binding public 0 indirect
use nvf_acc_common public 0 indirect
use cudafor_lib_la public 0 indirect
use cudafor_la public 0 direct
use mtiempos private
use mdmc2_pipeline private
use msync_gpu private
use mrand_gpu private
enduse
D 58 23 6 1 10 74 0 0 0 0 0
 10 73 11 10 73 74
D 61 23 6 1 11 74 0 0 0 0 0
 0 74 11 11 74 74
D 64 23 6 1 10 74 0 0 0 0 0
 10 73 11 10 73 74
D 67 23 6 1 11 74 0 0 0 0 0
 0 74 11 11 74 74
D 173 26 854 1184 853 7
D 221 22 7
D 223 22 7
D 225 22 7
D 227 22 7
D 229 22 7
D 231 22 7
D 922 26 1756 8 1755 7
D 931 26 1759 8 1758 7
D 940 26 1756 8 1755 7
D 961 26 1846 8 1845 7
D 4799 23 173 1 11 9821 0 0 1 0 0
 0 9820 11 11 9821 9821
D 4802 23 173 1 11 9822 0 0 1 0 0
 0 9820 11 11 9822 9822
S 624 24 0 0 0 6 1 0 5012 10005 0 A 0 0 0 0 B 0 1 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 1 0 0 0 0 0 0 msteps
S 632 23 0 0 0 6 1581 624 5088 4 0 A 0 0 0 0 B 400000 14 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 k_split_seeds
S 633 23 0 0 0 9 1560 624 5102 4 0 A 0 0 0 0 B 400000 14 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 rand1p_gpu
S 635 23 0 0 0 9 1737 624 5123 4 0 A 0 0 0 0 B 400000 15 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 sincroniza_constantes_gpu
S 636 23 0 0 0 9 1739 624 5149 4 0 A 0 0 0 0 B 400000 15 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 sincroniza_etrial_gpu
S 640 23 0 0 0 6 16083 624 5205 4 0 A 0 0 0 0 B 400000 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 inicializa_pipeline
S 641 23 0 0 0 6 16086 624 5225 4 0 A 0 0 0 0 B 400000 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 lanza_pipeline
S 642 23 0 0 0 9 15886 624 5240 4 0 A 0 0 0 0 B 400000 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 atom_p
S 643 23 0 0 0 9 15895 624 5247 4 0 A 0 0 0 0 B 400000 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 sprop_p
S 644 23 0 0 0 9 15920 624 5255 4 0 A 0 0 0 0 B 400000 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 wf_p
S 649 23 0 0 0 6 15926 624 5288 4 0 A 0 0 0 0 B 400000 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 kin_p
S 650 23 0 0 0 9 15932 624 5294 4 0 A 0 0 0 0 B 400000 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 eimp_p
S 651 23 0 0 0 9 15938 624 5301 4 0 A 0 0 0 0 B 400000 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 erot_p
S 652 23 0 0 0 9 15944 624 5308 4 0 A 0 0 0 0 B 400000 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 pot_p
S 653 23 0 0 0 9 15950 624 5314 4 0 A 0 0 0 0 B 400000 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 ene_p
S 654 23 0 0 0 9 15904 624 5320 4 0 A 0 0 0 0 B 400000 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 dwf_p
S 655 23 0 0 0 9 15913 624 5326 4 0 A 0 0 0 0 B 400000 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 dphi_p
S 656 23 0 0 0 6 15968 624 5333 4 0 A 0 0 0 0 B 400000 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 irn_p
S 657 23 0 0 0 6 15974 624 5339 4 0 A 0 0 0 0 B 400000 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 nsons_p
S 659 23 0 0 0 6 16175 624 5356 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 i8t
S 660 23 0 0 0 9 16204 624 5360 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 tiempos_tic
S 661 23 0 0 0 9 16208 624 5372 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 tiempos_toc
S 662 23 0 0 0 9 16210 624 5384 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 tiempos_reset
S 663 23 0 0 0 9 16213 624 5398 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 tiempos_escribe4
S 664 23 0 0 0 9 16178 624 5415 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 t_hpsi
S 665 23 0 0 0 9 16184 624 5422 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 t_rota
S 666 23 0 0 0 9 16185 624 5429 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 t_random
S 667 23 0 0 0 9 16186 624 5438 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 t_dmc2call
S 668 23 0 0 0 9 16187 624 5449 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 t_pasodmc_body
S 669 23 0 0 0 9 16188 624 5464 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 t_total4
S 670 23 0 0 0 9 16189 624 5473 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 t_sync7
S 671 23 0 0 0 9 16190 624 5481 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 t_pack7
S 672 23 0 0 0 9 16191 624 5489 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 t_h2d7
S 673 23 0 0 0 9 16192 624 5496 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 t_kernel7
S 674 23 0 0 0 9 16193 624 5506 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 t_d2h7
S 675 23 0 0 0 9 16194 624 5513 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 t_unpack7
S 676 23 0 0 0 9 16195 624 5523 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 t_repart7
S 677 23 0 0 0 9 16196 624 5533 4 0 A 0 0 0 0 B 400000 23 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 t_pasodmc_gpu_pipeline_body
S 678 3 0 0 0 6 1 1 0 0 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 4 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 6
S 679 3 0 0 0 6 1 1 0 0 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 8 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 6
S 680 3 0 0 0 6 1 1 0 0 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 2 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 6
S 695 3 0 0 0 7 1 1 0 0 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 8 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 7
S 696 3 0 0 0 7 1 1 0 0 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 9 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 7
S 697 3 0 0 0 6 1 1 0 0 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 3 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 6
R 726 7 18 mparametros nnup$ac
R 728 7 20 mparametros nndw$ac
R 769 6 61 mparametros nwalkers
S 827 3 0 0 0 7 1 1 0 0 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 7
R 853 25 22 mtipos walker
R 854 5 23 mtipos lw walker
R 855 5 24 mtipos atom walker
R 857 5 26 mtipos atom$sd walker
R 858 5 27 mtipos atom$p walker
R 859 5 28 mtipos atom$o walker
R 861 5 30 mtipos dwf walker
R 863 5 32 mtipos dwf$sd walker
R 864 5 33 mtipos dwf$p walker
R 865 5 34 mtipos dwf$o walker
R 867 5 36 mtipos delta walker
R 869 5 38 mtipos delta$sd walker
R 870 5 39 mtipos delta$p walker
R 871 5 40 mtipos delta$o walker
R 873 5 42 mtipos hb2m walker
R 875 5 44 mtipos hb2m$sd walker
R 876 5 45 mtipos hb2m$p walker
R 877 5 46 mtipos hb2m$o walker
R 879 5 48 mtipos sigma1 walker
R 881 5 50 mtipos sigma1$sd walker
R 882 5 51 mtipos sigma1$p walker
R 883 5 52 mtipos sigma1$o walker
R 885 5 54 mtipos sigma2 walker
R 887 5 56 mtipos sigma2$sd walker
R 888 5 57 mtipos sigma2$p walker
R 889 5 58 mtipos sigma2$o walker
R 891 5 60 mtipos sprop walker
R 892 5 61 mtipos dangle walker
R 893 5 62 mtipos b walker
R 894 5 63 mtipos sig1rot walker
R 895 5 64 mtipos sig2rot walker
R 896 5 65 mtipos sig1hrot walker
R 897 5 66 mtipos sig2hrot walker
R 898 5 67 mtipos dphi walker
R 899 5 68 mtipos eje0 walker
R 900 5 69 mtipos pos0 walker
R 908 26 77 mtipos +
R 910 26 79 mtipos -
R 912 26 81 mtipos *
R 946 14 115 mtipos inicivec3
R 950 14 119 mtipos copiavec3
R 954 14 123 mtipos copialoc
R 958 14 127 mtipos copiawalker
R 1560 14 12 mrand_gpu rand1p_gpu
R 1581 14 33 mrand_gpu k_split_seeds
R 1737 14 44 msync_gpu sincroniza_constantes_gpu
R 1739 14 46 msync_gpu sincroniza_etrial_gpu
R 1755 25 7 iso_c_binding c_ptr
R 1756 5 8 iso_c_binding val c_ptr
R 1758 25 10 iso_c_binding c_funptr
R 1759 5 11 iso_c_binding val c_funptr
R 1793 6 45 iso_c_binding c_null_ptr$ac
R 1795 6 47 iso_c_binding c_null_funptr$ac
R 1796 26 48 iso_c_binding ==
R 1798 26 50 iso_c_binding !=
R 1845 25 6 nvf_acc_common c_devptr
R 1846 5 7 nvf_acc_common cptr c_devptr
R 1852 6 13 nvf_acc_common c_null_devptr$ac
R 1900 14 61 nvf_acc_common __pgf90_assign_int_to_dim3
R 15886 7 172 mdmc2_pipeline atom_p
R 15895 7 181 mdmc2_pipeline sprop_p
R 15904 7 190 mdmc2_pipeline dwf_p
R 15913 7 199 mdmc2_pipeline dphi_p
R 15920 7 206 mdmc2_pipeline wf_p
R 15926 7 212 mdmc2_pipeline kin_p
R 15932 7 218 mdmc2_pipeline eimp_p
R 15938 7 224 mdmc2_pipeline erot_p
R 15944 7 230 mdmc2_pipeline pot_p
R 15950 7 236 mdmc2_pipeline ene_p
R 15968 7 254 mdmc2_pipeline irn_p
R 15974 7 260 mdmc2_pipeline nsons_p
R 16083 14 369 mdmc2_pipeline inicializa_pipeline
R 16086 14 372 mdmc2_pipeline lanza_pipeline
R 16175 16 1 mtiempos i8t
R 16178 6 4 mtiempos t_hpsi
R 16184 6 10 mtiempos t_rota
R 16185 6 11 mtiempos t_random
R 16186 6 12 mtiempos t_dmc2call
R 16187 6 13 mtiempos t_pasodmc_body
R 16188 6 14 mtiempos t_total4
R 16189 6 15 mtiempos t_sync7
R 16190 6 16 mtiempos t_pack7
R 16191 6 17 mtiempos t_h2d7
R 16192 6 18 mtiempos t_kernel7
R 16193 6 19 mtiempos t_d2h7
R 16194 6 20 mtiempos t_unpack7
R 16195 6 21 mtiempos t_repart7
R 16196 6 22 mtiempos t_pasodmc_gpu_pipeline_body
R 16204 14 30 mtiempos tiempos_tic
R 16208 14 34 mtiempos tiempos_toc
R 16210 14 36 mtiempos tiempos_reset
R 16213 14 39 mtiempos tiempos_escribe4
S 16223 16 0 0 0 6 1 624 5561 14 400000 A 0 0 0 0 B 0 0 0 0 0 0 0 0 4 13 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 i4
S 16224 16 0 0 0 6 1 624 5564 14 400000 A 0 0 0 0 B 0 0 0 0 0 0 0 0 8 15 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 i8
S 16225 16 0 0 0 6 1 624 5567 14 400000 A 0 0 0 0 B 0 0 0 0 0 0 0 0 8 15 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 r8
S 16226 26 0 0 0 0 1 624 6898 4 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 999 5 0 0 0 0 0 624 0 0 0 0 =
O 16226 5 1900 958 954 950 946
S 16227 23 5 0 0 0 16231 624 111665 0 0 A 0 0 0 0 B 0 37 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 pasodmc
S 16228 1 3 3 0 6 1 16227 8728 4 3000 A 0 0 0 0 B 0 37 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 nwpaso
S 16229 1 3 2 0 10 1 16227 111673 4 3000 A 0 0 0 0 B 0 37 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 egrow
S 16230 7 3 3 0 4799 1 16227 8735 800204 3000 A 0 0 0 0 B 0 37 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 wsim
S 16231 14 5 0 0 0 1 16227 111665 200 400000 A 0 0 0 0 B 0 37 0 0 0 0 0 5673 3 0 0 0 0 0 0 0 0 0 0 0 0 37 0 624 0 0 0 0 pasodmc pasodmc 
F 16231 3 16228 16229 16230
S 16232 6 1 0 0 7 1 16227 111679 40800006 3000 A 0 0 0 0 B 0 40 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 z_e_9820
S 16233 23 5 0 0 0 16237 624 111688 0 0 A 0 0 0 0 B 0 114 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 pasodmc_gpu_pipeline
S 16234 6 3 3 0 6 1 16233 8728 800004 3000 A 0 0 0 0 B 0 114 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 nwpaso
S 16235 1 3 2 0 10 1 16233 111673 4 3000 A 0 0 0 0 B 0 114 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 egrow
S 16236 7 3 3 0 4802 1 16233 8735 800204 3000 A 0 0 0 0 B 0 114 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 wsim
S 16237 14 5 0 0 0 1 16233 111688 200 400000 A 0 0 0 0 B 0 114 0 0 0 0 0 5677 3 0 0 0 0 0 0 0 0 0 0 0 0 114 0 624 0 0 0 0 pasodmc_gpu_pipeline pasodmc_gpu_pipeline 
F 16237 3 16234 16235 16236
S 16238 6 1 0 0 7 1 16233 111679 40800006 3000 A 0 0 0 0 B 0 117 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 z_e_9820
S 16239 23 5 0 0 0 16242 624 111709 0 0 A 0 0 0 0 B 0 388 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 dmc2
S 16240 1 3 3 0 173 1 16239 7035 4 3000 A 0 0 0 0 B 0 388 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 w1
S 16241 1 3 2 0 6 1 16239 111174 4 3000 A 0 0 0 0 B 0 388 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 nsons
S 16242 14 5 0 0 0 1 16239 111709 0 400000 A 0 0 0 0 B 0 388 0 0 0 0 0 5681 2 0 0 0 0 0 0 0 0 0 0 0 0 388 0 624 0 0 0 0 dmc2 dmc2 
F 16242 2 16240 16241
S 16243 23 5 0 0 0 16245 624 111714 0 0 A 0 0 0 0 B 0 470 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 pasomet
S 16244 1 3 3 0 173 1 16243 7035 4 3000 A 0 0 0 0 B 0 470 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 w1
S 16245 14 5 0 0 0 1 16243 111714 0 400000 A 0 0 0 0 B 0 470 0 0 0 0 0 5684 1 0 0 0 0 0 0 0 0 0 0 0 0 470 0 624 0 0 0 0 pasomet pasomet 
F 16245 1 16244
A 13 2 0 0 0 6 678 0 0 0 13 0 0 0 0 0 0 0 0 0 0 0
A 15 2 0 0 0 6 679 0 0 0 15 0 0 0 0 0 0 0 0 0 0 0
A 43 2 0 0 0 6 680 0 0 0 43 0 0 0 0 0 0 0 0 0 0 0
A 44 2 0 0 0 6 697 0 0 0 44 0 0 0 0 0 0 0 0 0 0 0
A 73 2 0 0 0 7 695 0 0 0 73 0 0 0 0 0 0 0 0 0 0 0
A 74 2 0 0 0 7 696 0 0 0 74 0 0 0 0 0 0 0 0 0 0 0
A 94 1 0 1 0 58 726 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
A 105 1 0 1 0 64 728 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
A 110 2 0 0 0 7 827 0 0 0 110 0 0 0 0 0 0 0 0 0 0 0
A 405 1 0 0 0 922 1793 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
A 408 1 0 0 0 931 1795 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
A 471 1 0 0 265 961 1852 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
A 9818 1 0 0 7799 6 769 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
A 9819 4 0 0 6190 6 9818 0 43 0 0 0 0 3 0 0 0 0 0 0 0 0
A 9820 7 0 0 7396 7 9819 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
A 9821 1 0 0 8821 7 16232 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
A 9822 1 0 0 6259 7 16238 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
Z
J 24 1 1
V 94 58 7 0
R 0 61 0 0
A 0 6 0 0 1 2 1
A 0 6 0 0 1 3 1
A 0 6 0 0 1 3 1
A 0 6 0 0 1 43 1
A 0 6 0 0 1 44 1
A 0 6 0 0 1 13 1
A 0 6 0 0 1 13 1
A 0 6 0 0 1 13 1
A 0 6 0 0 1 13 0
J 25 1 1
V 105 64 7 0
R 0 67 0 0
A 0 6 0 0 1 2 1
A 0 6 0 0 1 2 1
A 0 6 0 0 1 3 1
A 0 6 0 0 1 3 1
A 0 6 0 0 1 3 1
A 0 6 0 0 1 3 1
A 0 6 0 0 1 43 1
A 0 6 0 0 1 44 1
A 0 6 0 0 1 13 0
J 133 1 1
V 405 922 7 0
S 0 922 0 0 0
A 0 6 0 0 1 2 0
J 134 1 1
V 408 931 7 0
S 0 931 0 0 0
A 0 6 0 0 1 2 0
J 36 1 1
V 471 961 7 0
S 0 961 0 0 0
A 0 940 0 0 1 405 0
T 853 173 0 0 0 0
A 858 7 221 0 1 2 1
A 857 7 0 110 1 10 1
A 864 7 223 0 1 2 1
A 863 7 0 110 1 10 1
A 870 7 225 0 1 2 1
A 869 7 0 110 1 10 1
A 876 7 227 0 1 2 1
A 875 7 0 110 1 10 1
A 882 7 229 0 1 2 1
A 881 7 0 110 1 10 1
A 888 7 231 0 1 2 1
A 887 7 0 110 1 10 0
Z
