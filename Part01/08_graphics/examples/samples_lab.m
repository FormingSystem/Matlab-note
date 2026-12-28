function fig = samples_lab(number,visibility)
% 输入 samples_lab 或 samples_lab(4)，选择清单，再单击“运行本例”。
% 右栏保留原坐标及缺测位置。为便于读数，加粗线、放大标记，图例移到轴外。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive,mustBeLessThanOrEqual(number,18)} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    notes = {
        '三个圆圈对应回显的三行。横轴画到 6 ms，最后一笔读数在 4 ms。'
        '连线经过 1 ms，那里却没有圆圈。回显最后的 0 表明横坐标中没有 1。'
        '从 2 ms 到 6 ms 相隔 4 ms，这两笔之间的水平距离是两侧的两倍。'
        '横坐标仍有 5 项。3 ms 对应 NaN，那里没有圆圈，2 ms 到 6 ms 之间也没有连线。'
        '筛选后，2 ms 和 6 ms 成了相邻两项。连线跨过 3 ms，此处仍没有读数。'
        '第三个圆圈落在横轴上。3 ms 时测到 0 mA，这一项通过了有效性检查。'
        '对照回显前两行。8 mA 原本对应 6 ms，错配后却被画在了 3 ms。'
        '三个有效读数都没有相邻的有效读数。即使指定实线，图上也只看得到三个圆圈。'
        '3 ms 距左端只有全程的四分之一。估计值为 5 mA，两端读数的平均值为 6 mA。'
        '两行回显相同。红菱形标出 3 ms 处的估计值 5 mA，两个蓝圈标出插值的依据。'
        '从左到右，三个红菱形对应回显中的第二、第三、第一笔查询。返回顺序跟随 q。'
        '红菱形在 3 ms 处，高度为 5 mA。按下标查第 3 项，取到的是 6 ms 处的 8 mA。'
        '两个端点都有读数。区间外的两项原先返回 NaN，指定外推后才得到两个红叉所示的值。'
        '3 ms 处补画了红菱形。原读数仍为 NaN，蓝线仍在这里断开。'
        '3 ms 处有红菱形，8 ms 处保留蓝圈。9 ms 超界，图上没有标记。'
        '蓝圈都不超过 8 mA。红虚线假设电流曾达到 10 mA，仅凭这四笔读数无法排除这种可能。'
        '横轴上的圆圈在 4 ms 处。删去缺测项后，零值排在第二位，仍对应原来的时刻。'
        '1 ms 处的红菱形对应 3 mA。9 ms 已超出有效读数的时间范围，没有画出估计点。'
    };
    fig = graphics_frame(number,visibility,'8.4　观测与插值','samples84.m', ...
        @readSamples,@drawSamples,notes);
end

function [code,output,panels] = readSamples(n,mode)
    if nargin<2, mode = 'run'; end
    [code,output,panels] = layers_case(n,mode,'samples84.m');
end

function state = drawSamples(view,n,p,~)
    first = p.Curves(1);
    count = nnz(isfinite(first.YData));
    switch n
        case 7
            label = '错例　后两个点的时刻有误';
        case 13
            label = '蓝圈　观测　　 红叉　外推';
        case 16
            label = '蓝圈　观测　　 红虚线　假设过程';
        otherwise
            if isscalar(p.Curves)
                label = sprintf('横坐标　%d 项　　 蓝圈　%d 个',numel(first.XData),count);
            else
                estimates = nnz(isfinite(p.Curves(2).YData));
                label = sprintf('蓝圈　%d 笔观测　　 红菱形　%d 个估计值',count,estimates);
            end
    end
    state = graphics_panels(view,p,'电流 (mA)',label);
end
