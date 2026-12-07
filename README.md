# AES 加密
加密和解密共用同一把 key
- block 長度 : 128 bit
- key 長度 : 128

AES-128 加密流程如下, 共會進行 11 round (initial 加 10 個 round key)
1. SubBytes(SBox): 非線性操作, 使 plaintext 和 key 的關係不易分析
2. ShiftRow: Row 裡的 data 不斷左移, 讓每一 column 的資訊可打散到到不同 column 中
3. MixColumns:
4. AddRoundKey: plaintext XOR key, 引入 key 的資訊
![alt text](AES_Operation.png)





### Data processing
將 128 bit 的 data 切成 4*4 個 block 進行 GF(2^8) 的操作
```
input      [127:0] din;  // data input

// convert to block form

          col0          col1          col2          col3
        din[127:96]   din[95:64]    din[63:32]    din[31:0]
       +------------+------------+------------+------------+
row 0  |    in0     |    in4     |    in8     |    in12    |
       | [127:120]  |  [95:88]   |  [63:56]   |  [31:24]   |
       +------------+------------+------------+------------+
row 1  |    in1     |    in5     |    in9     |    in13    |
       | [119:112]  |  [87:80]   |  [55:48]   |  [23:16]   |
       +------------+------------+------------+------------+
row 2  |    in2     |    in6     |    in10    |    in14    |
       | [111:104]  |  [79:72]   |  [47:40]   |  [15:8]    |
       +------------+------------+------------+------------+
row 3  |    in3     |    in7     |    in11    |    in15    |
       | [103:96]   |  [71:64]   |  [39:32]   |  [7:0]     |
       +------------+------------+------------+------------+

```


### SubBytes
直接利用 SBOX 做 lookup table



### Shift Rows
第 r row 向左 shift r 次

```
   輸入 state                      輸出 state

 | a0  a1  a2  a3 |   row 0   | a0  a1  a2  a3 |   不動
 | b0  b1  b2  b3 |   row 1   | b1  b2  b3  b0 |   左移 1
 | c0  c1  c2  c3 |   row 2   | c2  c3  c0  c1 |   左移 2
 | d0  d1  d2  d3 |   row 3   | d3  d0  d1  d2 |   左移 3
```


### Mix Column
因為 GF(2^8) 矩陣乘法
- 乘 2: value << 1
- 乘 3: (value << 1) ^ value

超過 8 bits 溢位時, 要 XOR 8'h1b

```
        輸入一欄                 矩陣                   輸出一欄

       | s0 |        | 2  3  1  1 |        | s0' |
       | s1 |   x    | 1  2  3  1 |   =    | s1' |
       | s2 |        | 1  1  2  3 |        | s2' |
       | s3 |        | 3  1  1  2 |        | s3' |
```