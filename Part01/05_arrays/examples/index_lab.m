function fig = index_lab(number,visibility)
% 运行 index_lab 或 index_lab(5)。从本章脚本读取清单，不需要额外工具箱。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    notes = {
        '第二帧乙通道的读数 28，同时出现在第二行和第二列。'
        '行号 3 出现两次。空选保留了两列，结果有零行。'
        '第一列数完才换列。第 4 项正好是乙通道的第一帧。'
        '把同一行下标给矩阵和列向量，比较 x 和 y 的方向。'
        '先看四个交点，再按编号 6、1 读出指定的两格。'
        '编号 7 算出第 3 列，原表却只有两列。'
        '第一列多了一格。原来第 4 项的 24 现在排第 5。'
        '给出四个数，还要看左边指定的是一块还是四个位置。'
        '逐格改写保留原类型。整表重新赋值后，检查 next。'
        '两个右值都从 10 起算。写到同一格时，后写的 15 留下。'
        '比较 A 与 B 的行数。注意没有写入读数的位置。'
        '只用了一行，下一帧应填第 2 行。追加却写到了第 3 行。'
        '先看第二行是否保留，再数每张表有几行、几列。'
        'B 只剩一行。再看从列向量 v 中删除一项后的方向。'
        'x 和 y 使用同一个 p。改变 p 的方向，哪一项会跟着变？'
        'y 的两个加数都加到旧值上，z 的第二次加法读到了新值。'
        '两格各验一个数，再检查其余四格是否保持原值。'
        '每行依次是帧号、通道号和读数。先看帧号，再看读数。'
    };
    fig = array_lab(number,visibility,'index_arrays.m','5.2','数组下标实验',notes);
end
