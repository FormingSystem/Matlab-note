function fig = review_lab(number,visibility)
% 运行 review_lab 或 review_lab(5)。从本章脚本读取清单，不需要额外工具箱。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    notes = {
        '第 4 格最后写入 0。共写三次，写过两格，非零的只剩一格。'
        '第 2 行第 1 列和第 1 行第 3 列，在原表中排第 2 和第 5。'
        '看第 2 页的第 2 行第 1 列。换轴读到 9，按列重排读到 8。'
        '左除得到一列解，乘回去得到原来的两项 5。逐项除得到两列。'
        '第二批仍占一格。拼接结果只有三个读数，看不出空批次的位置。'
        '第 2 笔是实测的零。两笔的均值是 2，只看非零值会得到 4。'
        '右乘对角矩阵放大第二列。逐项乘同一矩阵会把两个交叉位置清零。'
        '只剩一行时，两列均值仍应分别是 6 和 2。数字 4 混合了两路。'
        '上方五行是码值，下面五行是写入标记。只有第 2 行沿用了旧值。'
        '第 1 行的两个零都有效。第 3 行只缺第二路，第一路仍有负读数。'
        '从上到下读通道号、有效数、均值。7 号有三笔，31 号有四笔。'
        '从左到右读原行、帧号和峰值。7 号通道在第 52、13 帧都达到 1 mV。'
    };
    fig = array_lab(number,visibility,'array_review.m','第5章','章末练习',notes);
end
