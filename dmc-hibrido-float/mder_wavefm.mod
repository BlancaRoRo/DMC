V34 :0x24 mder_wavefm
15 mder_wavefm.cuf S624 0
12/12/2026  15:24:07
use mcuda_globals private
use mtipos private
enduse
D 58 26 646 24 645 7
D 79 26 663 1184 662 7
D 127 22 7
D 129 22 7
D 131 22 7
D 133 22 7
D 135 22 7
D 137 22 7
D 235 23 10 1 11 18 0 0 0 0 0
 0 18 11 11 18 18
D 238 23 58 1 11 124 0 0 1 0 0
 0 123 11 11 124 124
D 241 23 58 1 11 125 0 0 1 0 0
 0 123 11 11 125 125
D 244 23 58 1 11 125 0 0 1 0 0
 0 123 11 11 125 125
D 247 23 10 1 11 125 0 0 1 0 0
 0 123 11 11 125 125
S 624 24 0 0 0 6 1 0 5012 10005 0 A 0 0 0 0 B 0 2 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 2 0 0 0 0 0 0 mder_wavefm
S 626 23 0 0 0 9 645 624 5031 4 0 A 0 0 0 0 B 400000 3 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 vec3
S 628 23 0 0 0 6 832 624 5048 4 0 A 0 0 0 0 B 400000 4 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 nhe4
S 629 23 0 0 0 6 833 624 5053 4 0 A 0 0 0 0 B 400000 4 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 nhe3
S 630 23 0 0 0 6 831 624 5058 4 0 A 0 0 0 0 B 400000 4 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 ngatom
S 631 3 0 0 0 6 1 1 0 0 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 4 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 6
S 632 3 0 0 0 6 1 1 0 0 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 8 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 6
S 633 3 0 0 0 7 1 1 0 0 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 3 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 7
S 634 3 0 0 0 7 1 1 0 0 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 7
R 645 25 5 mtipos vec3
R 646 5 6 mtipos comp vec3
R 662 25 22 mtipos walker
R 663 5 23 mtipos lw walker
R 664 5 24 mtipos atom walker
R 666 5 26 mtipos atom$sd walker
R 667 5 27 mtipos atom$p walker
R 668 5 28 mtipos atom$o walker
R 670 5 30 mtipos dwf walker
R 672 5 32 mtipos dwf$sd walker
R 673 5 33 mtipos dwf$p walker
R 674 5 34 mtipos dwf$o walker
R 676 5 36 mtipos delta walker
R 678 5 38 mtipos delta$sd walker
R 679 5 39 mtipos delta$p walker
R 680 5 40 mtipos delta$o walker
R 682 5 42 mtipos hb2m walker
R 684 5 44 mtipos hb2m$sd walker
R 685 5 45 mtipos hb2m$p walker
R 686 5 46 mtipos hb2m$o walker
R 688 5 48 mtipos sigma1 walker
R 690 5 50 mtipos sigma1$sd walker
R 691 5 51 mtipos sigma1$p walker
R 692 5 52 mtipos sigma1$o walker
R 694 5 54 mtipos sigma2 walker
R 696 5 56 mtipos sigma2$sd walker
R 697 5 57 mtipos sigma2$p walker
R 698 5 58 mtipos sigma2$o walker
R 700 5 60 mtipos sprop walker
R 701 5 61 mtipos dangle walker
R 702 5 62 mtipos b walker
R 703 5 63 mtipos sig1rot walker
R 704 5 64 mtipos sig2rot walker
R 705 5 65 mtipos sig1hrot walker
R 706 5 66 mtipos sig2hrot walker
R 707 5 67 mtipos dphi walker
R 708 5 68 mtipos eje0 walker
R 709 5 69 mtipos pos0 walker
R 712 26 72 mtipos =
R 717 26 77 mtipos +
R 719 26 79 mtipos -
R 721 26 81 mtipos *
R 831 6 4 mcuda_globals ngatom
R 832 6 5 mcuda_globals nhe4
R 833 16 6 mcuda_globals nhe3
S 881 16 0 0 0 6 1 624 5065 14 400000 A 0 0 0 0 B 0 0 0 0 0 0 0 0 4 13 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 i4
S 883 16 1 0 0 6 1 624 5071 14 400000 A 0 0 0 0 B 0 0 0 0 0 0 0 0 8 15 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 r8
S 886 7 4 0 0 235 1 624 6204 808004 0 A 0 0 0 0 B 0 10 0 0 0 0 0 0 0 0 0 0 888 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 pmix
S 888 11 0 0 0 9 852 624 6209 40808000 805000 A 0 0 0 0 B 0 12 0 0 0 24 0 0 886 886 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 _mder_wavefm$16
S 889 23 5 0 3 0 892 624 6225 0 0 A 0 0 0 0 B 0 15 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 wavefm
S 890 7 3 1 0 238 1 889 5189 800204 3000 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 atom
S 891 1 3 2 0 10 1 889 5118 4 3000 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 wfm
S 892 14 5 0 3 0 1 889 6225 200 400000 A 0 0 0 0 B 0 15 0 0 0 0 0 67 2 0 0 0 0 0 0 0 0 0 0 0 0 15 0 624 0 0 0 0 wavefm wavefm 
F 892 2 890 891
S 893 6 1 0 0 7 1 889 6232 40808006 3000 A 0 0 0 0 B 0 16 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 z_e_516
S 894 23 5 0 3 0 898 624 6240 0 0 A 0 0 0 0 B 0 40 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 derwavefm
S 895 7 3 1 0 241 1 894 5189 800204 3000 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 atom
S 896 7 3 2 0 244 1 894 6174 800204 3000 A 0 0 0 0 B 0 40 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 d1wf
S 897 7 3 2 0 247 1 894 6179 800204 3000 A 0 0 0 0 B 0 40 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 d2wf
S 898 14 5 0 3 0 1 894 6240 200 400000 A 0 0 0 0 B 0 40 0 0 0 0 0 70 3 0 0 0 0 0 0 0 0 0 0 0 0 40 0 624 0 0 0 0 derwavefm derwavefm 
F 898 3 895 896 897
S 899 6 1 0 0 7 1 894 6250 40808006 3000 A 0 0 0 0 B 0 41 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 z_e_123
A 13 2 0 0 0 6 631 0 0 0 13 0 0 0 0 0 0 0 0 0 0 0
A 15 2 0 0 0 6 632 0 0 0 15 0 0 0 0 0 0 0 0 0 0 0
A 18 2 0 0 0 7 633 0 0 0 18 0 0 0 0 0 0 0 0 0 0 0
A 19 2 0 0 0 7 634 0 0 0 19 0 0 0 0 0 0 0 0 0 0 0
A 122 1 0 0 0 6 831 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
A 123 7 0 0 0 7 122 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
A 124 1 0 0 0 7 893 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
A 125 1 0 0 0 7 899 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
Z
T 662 79 0 0 0 0
A 667 7 127 0 1 2 1
A 666 7 0 19 1 10 1
A 673 7 129 0 1 2 1
A 672 7 0 19 1 10 1
A 679 7 131 0 1 2 1
A 678 7 0 19 1 10 1
A 685 7 133 0 1 2 1
A 684 7 0 19 1 10 1
A 691 7 135 0 1 2 1
A 690 7 0 19 1 10 1
A 697 7 137 0 1 2 1
A 696 7 0 19 1 10 0
Z
