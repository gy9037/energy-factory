### equiv per-lane OperatingStep ms (driver timing, after the caller deep copy)

| case | run | ref steps | new_cache steps | new_nocache steps | wrapper wall_s | load at start |
|---|---|---|---|---|---:|---|
| small | r1 | 33625.6 total | 3406.6 total | 18761.7 total | 63.6 | { 49.67 39.10 37.91 } |
| small | r2 | 25686.4 total | 3296.8 total | 14500.1 total | 48.5 | { 32.99 36.48 37.02 } |
| small | r3 | 32216.7 total | 3833.2 total | 16512.8 total | 60.8 | { 31.40 35.54 36.64 } |
| large-c | r1 | 72978 | 58873 | 47209 | 180.9 | { 40.92 37.35 37.21 } |
| large-c | r2 | 47447 | 54750 | 40442 | 144.0 | { 44.26 41.87 39.31 } |
| large-c | r3 | 79296 | 53127 | 36162 | 170.0 | { 37.62 39.96 38.91 } |
| large-d | r1 | 28803 + 40897 | 29015 + 35108 | 23162 + 44677 | 203.0 | { 27.94 38.10 38.62 } |
| large-d | r2 | 30177 + 26625 | 32098 + 22773 | 21323 + 23003 | 158.0 | { 45.14 38.10 38.20 } |
| large-d | r3 | 25274 + 27171 | 24791 + 19038 | 21121 + 19273 | 138.7 | { 28.38 33.09 36.06 } |

### dense model layer (K=45 samples per run; us; p50 / p90 / max)

| item | r1 | r2 | r3 |
|---|---|---|---|
| plain_caller_dup_us | 3098 / 4197 / 5367 | 3031 / 3830 / 8206 | 2924 / 3886 / 5506 |
| plain_step_us | 8593 / 12485 / 17450 | 8119 / 9788 / 26180 | 7665 / 9580 / 12480 |
| plain_dup_plus_step_us | 12152 / 16870 / 21593 | 11361 / 13323 / 34386 | 10717 / 12772 / 16613 |
| ref_caller_dup_us | 2989 / 4373 / 5904 | 2977 / 4379 / 7865 | 2938 / 3463 / 5000 |
| ref_step_us | 14140 / 18608 / 24224 | 13099 / 17401 / 29946 | 13366 / 15470 / 21285 |
| ref_dup_plus_step_us | 17297 / 22318 / 27156 | 16313 / 20832 / 33510 | 16285 / 18712 / 24157 |
| new_caller_dup_us | 3018 / 4095 / 6625 | 2967 / 4678 / 5856 | 2909 / 3934 / 6259 |
| new_step_us | 8528 / 12390 / 14058 | 8442 / 11429 / 40327 | 8459 / 10194 / 14324 |
| new_dup_plus_step_us | 11572 / 15767 / 18617 | 11747 / 16861 / 45562 | 11512 / 13247 / 20583 |
| validate_us | 18551 / 26466 / 30560 | 18318 / 23359 / 64790 | 18234 / 22552 / 31002 |
| payload_text_us | 12331 / 16913 / 18443 | 11563 / 16715 / 46408 | 11405 / 13310 / 14164 |
| envelope_bytes_us | 12975 / 18868 / 26751 | 13121 / 19165 / 30570 | 12817 / 14899 / 17626 |
| commit_us | 137468 / 184798 / 218895 | 139290 / 205489 / 235728 | 134879 / 155552 / 185939 |

### dense Session.frame / FormalMain._process (45 calls per run; us; p50 / p90 / max)

| layer | part | item | r1 | r2 | r3 |
|---|---|---|---|---|---|
| session | no_save | call_us | 13181 / 15726 / 28643 (n=42) | 15175 / 19229 / 22122 (n=42) | 14375 / 18265 / 33953 (n=42) |
| session | no_save | operating_step_us | 8179 / 9028 / 12480 (n=42) | 8937 / 12188 / 15689 (n=42) | 8951 / 10211 / 21128 (n=42) |
| session | no_save | outside_operating_step_us | 5027 / 6591 / 19389 (n=42) | 5860 / 6933 / 8975 (n=42) | 5475 / 8418 / 15234 (n=42) |
| session | save_point | call_us | 165629 / 173492 / 173492 (n=3) | 171398 / 201047 / 201047 (n=3) | 190485 / 199250 / 199250 (n=3) |
| session | save_point | operating_step_us | 8584 / 9051 / 9051 (n=3) | 9081 / 10732 / 10732 (n=3) | 9739 / 10529 / 10529 (n=3) |
| session | save_point | outside_operating_step_us | 157045 / 164441 / 164441 (n=3) | 163067 / 190315 / 190315 (n=3) | 179956 / 190354 / 190354 (n=3) |
| ui | no_save | call_us | 14403 / 16500 / 18885 (n=42) | 15618 / 18521 / 26431 (n=42) | 15205 / 17124 / 20596 (n=42) |
| ui | no_save | operating_step_us | 8070 / 9507 / 10623 (n=42) | 8745 / 10953 / 15545 (n=42) | 8523 / 10017 / 11084 (n=42) |
| ui | no_save | outside_operating_step_us | 6271 / 7743 / 9850 (n=42) | 6784 / 8972 / 14581 (n=42) | 6331 / 7544 / 11113 (n=42) |
| ui | no_save | engine_frame_after_call_us | 3174 / 4123 / 6744 (n=42) | 3238 / 4307 / 7165 (n=42) | 3283 / 4093 / 7309 (n=42) |
| ui | save_point | call_us | 160393 / 182651 / 182651 (n=3) | 167811 / 186671 / 186671 (n=3) | 179611 / 208909 / 208909 (n=3) |
| ui | save_point | operating_step_us | 7881 / 8015 / 8015 (n=3) | 8491 / 12119 / 12119 (n=3) | 8234 / 8488 / 8488 (n=3) |
| ui | save_point | outside_operating_step_us | 152378 / 174770 / 174770 (n=3) | 159320 / 174552 / 174552 (n=3) | 171377 / 200421 / 200421 (n=3) |
| ui | save_point | engine_frame_after_call_us | 3975 / 4570 / 4570 (n=3) | 4098 / 4211 / 4211 (n=3) | 3700 / 4830 / 4830 (n=3) |

### block frames (one call each; ms)

| case | run | layer | frame | t_after | reason | call | OperatingStep | outside | engine frame after | cand. ticks | forecast ticks | hits | saved |
|---|---|---|---|---:|---|---:|---:|---:|---:|---:|---:|---:|---|
| block-c | r1 | session | 1 | 1081 | normal_expiry_no_funds | 88389.5 | 88061.3 | 328.2 | - | 1914 | 1440 | 0 | True |
| block-c | r1 | ui | 1 | 1081 | normal_expiry_no_funds | 44205.4 | 44079.0 | 126.4 | 22.9 | 1914 | 1440 | 0 | True |
| block-c | r2 | session | 1 | 1081 | normal_expiry_no_funds | 60512.4 | 59824.1 | 688.3 | - | 1914 | 1440 | 0 | True |
| block-c | r2 | ui | 1 | 1081 | normal_expiry_no_funds | 68239.2 | 68118.2 | 121.0 | 18.4 | 1914 | 1440 | 0 | True |
| block-c | r3 | session | 1 | 1081 | normal_expiry_no_funds | 36976.6 | 36889.9 | 86.7 | - | 1914 | 1440 | 0 | True |
| block-c | r3 | ui | 1 | 1081 | normal_expiry_no_funds | 43422.0 | 43314.4 | 107.6 | 59.1 | 1914 | 1440 | 0 | True |
| block-d | r1 | session | 1 | 1081 | waiting_for_existing_capacity | 31976.5 | 31965.1 | 11.3 | - | 1926 | 360 | 0 | False |
| block-d | r1 | session | 2 | 1082 | waiting_for_existing_capacity | 41401.3 | 41374.0 | 27.3 | - | 1926 | 0 | 1 | False |
| block-d | r1 | ui | 1 | 1081 | waiting_for_existing_capacity | 34764.5 | 34752.6 | 12.0 | 20.6 | 1926 | 360 | 0 | False |
| block-d | r1 | ui | 2 | 1082 | waiting_for_existing_capacity | 37281.0 | 37262.1 | 18.9 | 27.6 | 1926 | 0 | 1 | False |
| block-d | r2 | session | 1 | 1081 | waiting_for_existing_capacity | 36457.2 | 36453.0 | 4.2 | - | 1926 | 360 | 0 | False |
| block-d | r2 | session | 2 | 1082 | waiting_for_existing_capacity | 35542.3 | 35535.1 | 7.3 | - | 1926 | 0 | 1 | False |
| block-d | r2 | ui | 1 | 1081 | waiting_for_existing_capacity | 24043.3 | 24020.3 | 23.0 | 38.8 | 1926 | 360 | 0 | False |
| block-d | r2 | ui | 2 | 1082 | waiting_for_existing_capacity | 20376.2 | 20359.5 | 16.7 | 10.7 | 1926 | 0 | 1 | False |
| block-d | r3 | session | 1 | 1081 | waiting_for_existing_capacity | 23680.0 | 23672.6 | 7.3 | - | 1926 | 360 | 0 | False |
| block-d | r3 | session | 2 | 1082 | waiting_for_existing_capacity | 21578.0 | 21571.2 | 6.8 | - | 1926 | 0 | 1 | False |
| block-d | r3 | ui | 1 | 1081 | waiting_for_existing_capacity | 28727.8 | 28716.0 | 11.8 | 21.8 | 1926 | 360 | 0 | False |
| block-d | r3 | ui | 2 | 1082 | waiting_for_existing_capacity | 26968.1 | 26936.7 | 31.4 | 21.7 | 1926 | 0 | 1 | False |

### save-path components on the reopened block result (ms, 3 samples each)

| case | run | caller_dup | validate | envelope_bytes | commit |
|---|---|---|---|---|---|
| block-c | r1 | 2.0, 1.8, 1.9 | 14.8, 10.3, 10.2 | 5.7, 6.9, 5.6 | 74.0, 67.7, 63.9 |
| block-c | r2 | 1.6, 1.8, 2.0 | 12.0, 10.6, 9.7 | 7.3, 7.1, 6.5 | 70.6, 64.4, 66.0 |
| block-c | r3 | 1.4, 3.2, 7.5 | 15.7, 21.0, 23.6 | 9.9, 12.2, 8.2 | 117.0, 115.0, 79.3 |
| block-d | r1 | 3.1, 2.1, 3.1 | 19.2, 19.5, 11.7 | 7.8, 13.8, 9.6 | 92.1, 97.4, 108.6 |
| block-d | r2 | 1.4, 3.0, 2.5 | 11.0, 13.1, 11.9 | 6.9, 5.8, 7.7 | 69.5, 82.0, 75.5 |
| block-d | r3 | 1.2, 1.9, 1.9 | 9.5, 10.9, 9.9 | 5.7, 5.7, 5.5 | 82.4, 60.5, 65.3 |
