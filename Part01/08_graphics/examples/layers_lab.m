function fig = layers_lab(number,visibility)
% 输入 layers_lab 或 layers_lab(6)，选择清单，再单击“运行本例”。
% 右栏按原图的坐标范围、曲线和图例顺序重绘。图例移到轴外上方。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive,mustBeLessThanOrEqual(number,19)} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    notes = {
        '一次调用返回两条线。蓝色圆圈的末值为 5 V，红色方块的末值为 4 V。'
        '画乙路后，原来的 a 已失效。现在只剩红色虚线，横轴止于 3 ms。'
        '两行前两项都是 1。关闭叠画时两条线都还在，末项从 1 变成了 0。'
        '关掉叠画后，a 和 b 仍有效。再次调用 plot 后，图上只剩 3 V 的黑线。'
        '先画乙路，图例先列乙。对照图例中的红色方块与曲线末点，乙路最后一笔是 4 V。'
        '名称错位。图例把红色方块标成甲，但红线末值为 4 V，来自乙路的 v。'
        '图例按 a、b 排列。蓝线标甲，末值为 5 V。为方便读图，这里把图例移到轴外。'
        '两路电压之外又画了一条 3 V 基准线。图例随之增加了第三项。'
        '基准线仍在。关闭图例的自动更新后，图例只列出甲、乙两项。'
        '先画第 2 格的乙路。两图右端分别是 4 ms 和 3 ms，不能按横向位置直接对齐。'
        '范围统一后，3 ms 在两图中的横向位置相同。乙路的末点与右边框之间空出 1 ms。'
        '回显前两项是在关闭叠画之前读到的。上格保留甲路并加画了黑线，下格只有乙路。'
        '第一行是改过的数组，第二行是曲线的纵坐标。1 ms 处的圆圈仍在 1 V。'
        '两个 1 表明旧句柄仍有效，且与 a 指向同一条线。中间的点移到了 4 V。'
        '这幅图和【14】形状相同。回显第一项为 0，说明旧句柄已经失效。'
        '曲线保存了三个点。横轴只到 4 ms，能看见一段下降的虚线，看不到 5 ms 处的方块。'
        '恢复自动范围后，右端到达 5 ms。第三个方块出现在 1 V 处，读数没有改变。'
        '先画乙路，图例先列甲路。核对 4 ms 处的电流，甲为 2 mA，乙为 5 mA。'
        '甲路仍有三个点，末点在 4 ms。乙路新增第四个点，在 6 ms 处读到 3 mA。'
    };
    fig = graphics_frame(number,visibility,'8.3　多曲线','layers83.m', ...
        @layers_case,@drawLayers,notes);
end

function state = drawLayers(view,n,panels,~)
    yname = '电压 (V)';
    if n>=18
        yname = '电流 (mA)';
    end
    label = '';
    if isscalar(panels)
        p = panels;
        count = numel(p.Curves);
        if ismember(n,[8 9])
            label = sprintf('%d 条线　　 AutoUpdate　%s',count,p.LegendAutoUpdate);
        elseif ismember(n,[16 17])
            mode = '手动';
            if strcmp(p.XLimMode,'auto'), mode = '自动'; end
            label = sprintf('保存 %d 个点　　 横轴范围　%s',numel(p.Curves.XData),mode);
        else
            mode = 'off';
            if p.Hold, mode = 'on'; end
            label = sprintf('最终　%d 条线　　 hold %s',count,mode);
        end
    end
    state = graphics_panels(view,panels,yname,label);
end
