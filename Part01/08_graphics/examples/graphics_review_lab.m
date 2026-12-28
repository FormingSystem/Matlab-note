function fig = graphics_review_lab(number,visibility)
% 输入 graphics_review_lab(1)，选择清单后单击“运行本例”。
% 右栏按原坐标和线型重画。双图在各格上方补出单位和读图说明。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive,mustBeLessThanOrEqual(number,16)} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    notes = {
        '甲路第二个蓝圈在 4 s，与乙路第三个红叉重合。乙路第二个红叉在 1 s。两行回显依次列出原下标、帧号、时刻和电流。'
        '电流两次都升高 2 mA。前一段用时 2 ms，后一段用时 3 ms。先查横坐标，再比较斜率。'
        '从左端的 1 mA 沿线读到 6 mA。两条线相交的地方没有圆圈。回显每行对应原矩阵的一列。'
        '第一行中 h 仍有效，末值已改为 9。第二行中 h 已失效。右侧只剩 g 画出的红色折线。'
        '上格为空。蓝线落在下格，原有的红线被替换。两个 0 分别对应轴的归属和原句柄的有效性。'
        '蓝线画到指定的上格，下格的红线仍在。两个判断都返回 1。'
        '红色方块取自第一列。末值 3 mA 两路相同，要在 2 ms 处查出取错的 6 mA。'
        '改取第二列后，2 ms 处变为乙路的 5 mA，最后一个方块仍在 3 mA。'
        '删去缺测项后，0 ms 与 3 ms 成了相邻两笔。斜线经过 2 ms，该处没有圆圈。'
        '横坐标仍有四项。2 ms 处的 NaN 让连线断开，左端的圆圈单独保留。'
        '输入按毫秒计，横轴却写成秒。回显的最后一个横坐标仍是 5。'
        '横轴改为毫秒，输入与轴名相符。回显的三个横坐标与上一例完全相同。'
        '上格是甲路，下格是乙路。回显分别列出有效帧号。乙路在 3 ms 时读到零，仍有方块。'
        '上格 2 ms、下格 6 ms 处的黑菱形表示估计。圆圈和方块只画原来的观测，缺口仍保留。'
        '黑叉标在首笔严格超过 5 mA 的记录上。甲路是第 43 帧，乙路是第 42 帧。回显依次列帧号、时刻和电流。'
        '甲路的 8 mA 移到第 42 帧。上格黑菱形改在 3 ms，下格仍在 6 ms。最后两项分别是甲、乙的估计值。'
    };
    fig = graphics_frame(number,visibility,'第8章　章末练习','review87.m', ...
        @readReview,@drawReview,notes);
end

function [code,output,panels] = readReview(n,mode)
    if nargin<2, mode = 'run'; end
    [code,output,panels] = layers_case(n,mode,'review87.m');
end

function state = drawReview(view,n,panels,~)
    label = '';
    switch n
        case 1
            label = '蓝圈　甲路　　 红叉　乙路';
        case 2
            label = '横向读时间，纵向读电流';
        case 3
            label = '每列一条线，沿线找另一端';
        case 4
            label = '同一轴上重画后的结果';
        case {5,6}
            label = {sprintf('第 1 格　时间 (ms)　%d 条曲线',numel(panels(1).Curves)), ...
                '第 2 格　时间 (ms)　1 条曲线'};
        case {7,8}
            label = sprintf('2 ms 处的电流　%g mA',panels.Curves.YData(2));
        case {9,10}
            y = panels.Curves.YData;
            label = sprintf('保存 %d 对坐标　　 显示 %d 个圆圈',numel(y),nnz(isfinite(y)));
        case {11,12}
            label = '输入时刻的单位　毫秒';
        case 13
            label = {'甲路　时间 (ms)　蓝圈为观测','乙路　时间 (ms)　红方块为观测'};
        case {14,16}
            label = {'甲路　时间 (ms)　菱形为估计','乙路　时间 (ms)　菱形为估计'};
        case 15
            label = {'甲路　时间 (ms)　黑叉为首笔越限','乙路　时间 (ms)　黑叉为首笔越限'};
    end
    % 让重合处的叉号伸出原来的圆圈或方框，保留两种标记。
    if ismember(n,[1 15])
        for j = 1:numel(panels)
            panels(j).Curves(2).MarkerSize = 18;
        end
    end
    state = graphics_panels(view,panels,'电流 (mA)',label);
    set(findobj(view.graph,'Type','axes'),'TickDir','out')
end
