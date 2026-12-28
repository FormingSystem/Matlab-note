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
    for p = panels(:).'
        count = numel(p.Curves);
        if isscalar(panels)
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
            view.titleBox([982 642 557 49],label)
            region = [118 98 444 396];
            if ~isempty(p.Legend)
                region(4) = 349;
            end
        else
            % 格号决定上下位置，不能按创建坐标轴的先后顺序排列。
            offset = 284*(2-p.Tile);
            label = sprintf('第 %d 格　　 横轴　时间 (ms)　　 %d 条线',p.Tile,count);
            view.titleBox([982 363+offset 557 44],label)
            region = [118 66+offset 444 166];
        end
        a = axes(view.graph,'Units','pixels','Position',view.box(region), ...
            'FontUnits','pixels','FontName',view.ui,'FontSize',25*view.scale, ...
            'Tag','result','UserData',p.Tile,'LineWidth',1.2,'Box','on');
        a.Toolbar.Visible = 'off';
        h = gobjects(count,1);
        for j = 1:count
            c = p.Curves(j);
            % 只调整教学图窗的缩印尺寸，保留清单的颜色、虚实和标记类型。
            if c.LineWidth==0.5, c.LineWidth = 1.8; end
            if c.MarkerSize==6, c.MarkerSize = 10; end
            h(j) = line(a,c.XData,c.YData,'Color',c.Color,'LineStyle',c.LineStyle, ...
                'LineWidth',c.LineWidth,'Marker',c.Marker,'MarkerSize',c.MarkerSize, ...
                'DisplayName',c.DisplayName,'Tag','sample','UserData',j);
        end
        xlim(a,p.XLim)
        ylim(a,p.YLim)
        xticks(a,p.XLim(1):p.XLim(2))
        step = 1;
        if ~isscalar(panels) && diff(p.YLim)>=4, step = 2; end
        yticks(a,p.YLim(1):step:p.YLim(2))
        grid(a,'on')
        a.GridAlpha = 0.08;
        ylabel(a,yname)
        if isscalar(panels)
            xlabel(a,'时间 (ms)')
        end
        if ~isempty(p.Legend)
            % 保留故意标错名称的反例和未列入图例的基准线。
            legend(a,h(p.LegendOrder),p.Legend,'Location','northoutside', ...
                'Orientation','horizontal','Box','off','FontName',view.ui, ...
                'FontSize',20*view.scale,'AutoUpdate',p.LegendAutoUpdate);
            a.Position = view.box(region);
        end
    end
    state = '已运行';
end
