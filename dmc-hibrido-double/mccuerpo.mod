V34 :0x24 mccuerpo
12 mccuerpo.cuf S624 0
12/12/2026  15:14:28
use mcuda_globals private
use mtipos private
enduse
D 58 26 645 24 644 7
D 79 26 662 1184 661 7
D 127 22 7
D 129 22 7
D 131 22 7
D 133 22 7
D 135 22 7
D 137 22 7
D 148 23 58 1 11 99 0 0 1 0 0
 0 98 11 11 99 99
D 151 23 58 1 11 18 0 0 0 0 0
 0 18 11 11 18 18
D 154 23 10 1 11 104 0 0 1 0 0
 0 103 11 11 104 104
S 624 24 0 0 0 6 1 0 5012 10005 0 A 0 0 0 0 B 0 2 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 2 0 0 0 0 0 0 mccuerpo
S 626 23 0 0 0 9 644 624 5028 4 0 A 0 0 0 0 B 400000 3 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 vec3
S 628 23 0 0 0 6 780 624 5047 4 0 A 0 0 0 0 B 400000 4 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 ngatom
S 629 23 0 0 0 6 779 624 5054 4 0 A 0 0 0 0 B 400000 4 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 natom
S 630 3 0 0 0 6 1 1 0 0 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 4 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 6
S 631 3 0 0 0 6 1 1 0 0 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 8 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 6
S 632 3 0 0 0 7 1 1 0 0 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 3 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 7
S 633 3 0 0 0 7 1 1 0 0 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 17 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 7
R 644 25 5 mtipos vec3
R 645 5 6 mtipos comp vec3
R 661 25 22 mtipos walker
R 662 5 23 mtipos lw walker
R 663 5 24 mtipos atom walker
R 665 5 26 mtipos atom$sd walker
R 666 5 27 mtipos atom$p walker
R 667 5 28 mtipos atom$o walker
R 669 5 30 mtipos dwf walker
R 671 5 32 mtipos dwf$sd walker
R 672 5 33 mtipos dwf$p walker
R 673 5 34 mtipos dwf$o walker
R 675 5 36 mtipos delta walker
R 677 5 38 mtipos delta$sd walker
R 678 5 39 mtipos delta$p walker
R 679 5 40 mtipos delta$o walker
R 681 5 42 mtipos hb2m walker
R 683 5 44 mtipos hb2m$sd walker
R 684 5 45 mtipos hb2m$p walker
R 685 5 46 mtipos hb2m$o walker
R 687 5 48 mtipos sigma1 walker
R 689 5 50 mtipos sigma1$sd walker
R 690 5 51 mtipos sigma1$p walker
R 691 5 52 mtipos sigma1$o walker
R 693 5 54 mtipos sigma2 walker
R 695 5 56 mtipos sigma2$sd walker
R 696 5 57 mtipos sigma2$p walker
R 697 5 58 mtipos sigma2$o walker
R 699 5 60 mtipos sprop walker
R 700 5 61 mtipos dangle walker
R 701 5 62 mtipos b walker
R 702 5 63 mtipos sig1rot walker
R 703 5 64 mtipos sig2rot walker
R 704 5 65 mtipos sig1hrot walker
R 705 5 66 mtipos sig2hrot walker
R 706 5 67 mtipos dphi walker
R 707 5 68 mtipos eje0 walker
R 708 5 69 mtipos pos0 walker
R 711 26 72 mtipos =
R 716 26 77 mtipos +
R 718 26 79 mtipos -
R 720 26 81 mtipos *
R 779 6 3 mcuda_globals natom
R 780 6 4 mcuda_globals ngatom
S 802 16 0 0 0 6 1 624 5060 14 400000 A 0 0 0 0 B 0 0 0 0 0 0 0 0 4 13 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 i4
S 804 16 0 0 0 6 1 624 5066 14 400000 A 0 0 0 0 B 0 0 0 0 0 0 0 0 8 15 0 0 0 0 0 0 0 0 0 0 0 0 0 624 0 0 0 0 r8
S 807 23 5 0 3 0 811 624 5866 0 0 A 0 0 0 0 B 0 12 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 ccuerpo
S 808 7 3 1 0 148 1 807 5184 800204 3000 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 atom
S 809 7 3 1 0 151 1 807 5474 800004 3000 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 sprop
S 810 7 3 2 0 154 1 807 5874 800204 3000 A 0 0 0 0 B 0 12 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 rhesal
S 811 14 5 0 3 0 1 807 5866 200 400000 A 0 0 0 0 B 0 12 0 0 0 0 0 34 3 0 0 0 0 0 0 0 0 0 0 0 0 12 0 624 0 0 0 0 ccuerpo ccuerpo 
F 811 3 808 809 810
S 812 3 0 0 0 6 1 1 0 0 0 A 0 0 0 0 B 0 0 0 0 0 0 0 0 0 3 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 6
S 813 6 1 0 0 7 1 807 5881 40808006 3000 A 0 0 0 0 B 0 13 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 z_e_493
S 814 6 1 0 0 7 1 807 5889 40808006 3000 A 0 0 0 0 B 0 14 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0 z_e_497
A 13 2 0 0 0 6 630 0 0 0 13 0 0 0 0 0 0 0 0 0 0 0
A 15 2 0 0 0 6 631 0 0 0 15 0 0 0 0 0 0 0 0 0 0 0
A 18 2 0 0 0 7 632 0 0 0 18 0 0 0 0 0 0 0 0 0 0 0
A 19 2 0 0 0 7 633 0 0 0 19 0 0 0 0 0 0 0 0 0 0 0
A 97 1 0 0 0 6 779 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
A 98 7 0 0 0 7 97 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
A 99 1 0 0 0 7 813 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
A 100 1 0 0 0 6 780 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
A 101 2 0 0 0 6 812 0 0 0 101 0 0 0 0 0 0 0 0 0 0 0
A 102 4 0 0 0 6 100 0 101 0 0 0 0 3 0 0 0 0 0 0 0 0
A 103 7 0 0 0 7 102 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
A 104 1 0 0 0 7 814 0 0 0 0 0 0 0 0 0 0 0 0 0 0 0
Z
T 661 79 0 0 0 0
A 666 7 127 0 1 2 1
A 665 7 0 19 1 10 1
A 672 7 129 0 1 2 1
A 671 7 0 19 1 10 1
A 678 7 131 0 1 2 1
A 677 7 0 19 1 10 1
A 684 7 133 0 1 2 1
A 683 7 0 19 1 10 1
A 690 7 135 0 1 2 1
A 689 7 0 19 1 10 1
A 696 7 137 0 1 2 1
A 695 7 0 19 1 10 0
Z
