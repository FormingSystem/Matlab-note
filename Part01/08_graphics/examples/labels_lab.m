function fig = labels_lab(number,visibility)
% 输入 labels_lab 或 labels_lab(3)，选择清单后单击“运行本例”。
% PNG 按原文件缩放。其他图按对象坐标重绘，为读图放大字号、线宽和标记。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive,mustBeLessThanOrEqual(number,23)} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    notes = {
        '沿等高线读到 2 V、3 mF 和 6 V、1 mF。两组输入都给出标题中的 6 mC。'
        '横轴右端是 800 ms，最后一笔记录在 600 ms。400 ms 有刻度，却没有圆圈。'
        '图上写着 0.6 s。读回最后一点的横坐标仍是 600，要在该点加标注，横坐标也要填 600。'
        '图上仍写 0.6 s。现在数据、轴限和刻度位置都已换成秒，最后一点的横坐标是 0.6。'
        '只恢复刻度文字后，刻度位置仍是手动模式。最后两行表明文字、位置和范围都已恢复自动。'
        '文字的定位点在第二个圆圈，横坐标 200 ms，纵坐标 3 mA。文字从定位点向下排。'
        '竖线穿过第二个圆圈，横线标出 5 mA。两条参考线取值的单位不同。'
        '从左向右查看圆圈。前两笔没有超过 5 mA，第一笔严格越限的记录在 600 ms。'
        '交点在第二、三笔记录正中，横坐标为 400 ms。这里没有圆圈，只能从连线估计。'
        '竖线对应 0.4 s 的估计位置。文字标出第三笔记录，横坐标为 0.6 s。'
        '图例在左上角。读回的宽、高与指定的像素数一致，右侧显示整张 PNG 的缩略图。'
        '宽 8 英寸，每英寸 120 个像素，文件宽度为 960 像素。用同一办法核对高度。'
        '宽高的英寸数不变。分辨率加倍，两个方向的像素数都加倍。预览框仍和上一例一样大。'
        '文件只包含第二格的乙路。沿红线读数，电流先从 7 mA 降到 2 mA，再升到 4 mA。'
        '上下两格都写进同一张图。上方的甲路一直上升，下方的乙路先降后升。'
        '第一个 0 表示重开的图窗和原图窗不同。按标签 A 找到一条线，末项仍是 7 mA。'
        '第一个 1 表示 q 和 g 是同一个图窗。末项为修改后的 8 mA，不能据此断定文件也改了。'
        '两份文件分别重开。旧文件的末项仍为 7 mA，新文件的末项为 8 mA。右侧显示新文件。'
        '第二笔恰好达到 5 mA，第三笔才超过 5 mA。两行回显依次给出下标、时间和电流。'
        '尺寸正确，标题却是甲路。检查 1 s 处的蓝色圆圈，这一笔是 2 mA。'
        '改选乙路后，文件尺寸不变。1 s 处的红色方块是 7 mA，与上一张同一时刻的读数不同。'
        '左边的甲路在 1 s 处下降到 2 mA，右边的乙路升到 7 mA。两格合起来才是整张图片。'
        '在重开的图窗中只改乙路。原来两路末项都是 3 mA，现在甲路仍为 3 mA，乙路为 6 mA。'
    };
    fig = graphics_frame(number,visibility,'8.6　标注与导出','labels86.m', ...
        @labels_case,@drawLabel,notes);
    heading = findobj(fig,'Text','4　核对图形对象');
    heading.Text = '4　核对标注与文件';
end

function state = drawLabel(v,n,p,~)
    if ~isempty(p.Pixels)
        % 此处保留导出的整个图面，两种像素尺寸在同一个预览框中等比显示。
        [height,width,~] = size(p.Pixels);
        v.titleBox([982 642 557 49],sprintf('文件实图　%d × %d 像素',width,height))
        v.titleBox([982 141 557 49],caption(n,p.Axes))
        uiimage(v.graph,'ImageSource',p.Pixels,'ScaleMethod','fit', ...
            'Position',v.box([16 139 571 321]),'Tag','result');
    else
        t = p.Axes;
        if ~isempty(p.NewAxes), t = p.NewAxes; end
        v.titleBox([982 642 557 49],caption(n,t))
        for j = 1:numel(t)
            redraw(v,t(j),numel(t))
        end
    end
    state = '已运行';
end

function txt = caption(n,t)
    switch n
        case 1
            txt = '横轴读电压　纵轴读电容';
        case 2
            txt = '圆圈表示记录点';
        case {3,4}
            txt = sprintf('末点的横坐标　%g',t.Lines.XData(end));
        case 5
            txt = '恢复自动模式后的坐标轴';
        case 6
            txt = sprintf('文字定位点　(%g, %g)',t.Text.Position(1:2));
        case 7
            txt = sprintf('竖线　%g ms　　 横线　%g mA',t.XLines.Value,t.YLines.Value);
        case 8
            txt = '严格越限的第一笔记录';
        case 9
            txt = sprintf('阈值交点　%g ms，%g mA',t.XLines.Value,t.YLines.Value);
        case 10
            txt = sprintf('竖线　%g s　　 文字　%g s',t.XLines.Value,t.Text.Position(1));
        case 11
            txt = '甲路　蓝线和圆圈，带图例';
        case 12
            txt = '8 × 4.5 英寸　　120 dpi';
        case 13
            txt = '8 × 4.5 英寸　　240 dpi';
        case {14,21}
            txt = '乙路　红线和方块';
        case 15
            txt = '上图　甲路　　 下图　乙路';
        case {16,17,18}
            names = {'新图窗 g','复用的图窗 q','新文件重开的图窗 r'};
            txt = sprintf('%s　末项 %g mA',names{n-15},t.Lines.YData(end));
        case 19
            txt = '圆圈在阈值线上还是上方？';
        case 20
            txt = '甲路　蓝线和圆圈';
        case 22
            txt = '左图　甲路　　 右图　乙路';
        case 23
            txt = '重开的图窗 g　仅修改右图';
    end
end

function redraw(v,t,count)
    a = axes(v.graph);
    if ~isempty(t.Contour)
        c = t.Contour;
        [~,h] = contour(a,c.XData,c.YData,c.ZData,[c.LevelList c.LevelList]);
        h.LineWidth = 3;
        colormap(a,[0.07 0.24 0.72])
    end
    for j = 1:numel(t.Lines)
        c = t.Lines(j);
        line(a,c.XData,c.YData,'Color',c.Color,'LineStyle',c.LineStyle, ...
            'LineWidth',max(2,c.LineWidth),'Marker',c.Marker, ...
            'MarkerSize',max(10,c.MarkerSize),'Tag',c.Tag);
    end
    a.Tag = 'result';
    a.Toolbar.Visible = 'off';
    region = [9 3 585 515];
    if count==2
        % 两格并排时省去半格刻度，保留整数刻度和全部原始点。
        region = [3+300*(t.Tile-1) 3 300 515];
        xs = t.XTick==fix(t.XTick);
        ys = t.YTick==fix(t.YTick);
        t.XTick = t.XTick(xs);
        t.YTick = t.YTick(ys);
        t.XTickLabel = t.XTickLabel(xs);
        t.YTickLabel = t.YTickLabel(ys);
    end
    a.UserData = t.Tile;
    set(a,'FontUnits','pixels','FontSize',24*v.scale,'FontName',v.ui, ...
        'LineWidth',1.1,'Box','on','Units','pixels','OuterPosition',v.box(region))
    % 刻度向外画，让轴边的标记与刻度数字分开。
    if ~isempty(t.Lines), a.TickDir = 'out'; end
    xlim(a,t.XLim)
    ylim(a,t.YLim)
    xticks(a,t.XTick)
    yticks(a,t.YTick)
    xticklabels(a,t.XTickLabel)
    yticklabels(a,t.YTickLabel)
    xlabel(a,t.XLabel)
    ylabel(a,t.YLabel)
    title(a,t.Title)
    addReferences(v,a,@xline,t.XLines)
    addReferences(v,a,@yline,t.YLines)
    for j = 1:numel(t.Text)
        s = t.Text(j);
        text(a,s.Position(1),s.Position(2),s.String,'Color',s.Color, ...
            'HorizontalAlignment',s.HorizontalAlignment,'VerticalAlignment',s.VerticalAlignment, ...
            'FontUnits','pixels','FontSize',23*v.scale,'FontName',v.ui);
    end
end

function addReferences(v,a,draw,refs)
    for j = 1:numel(refs)
        r = refs(j);
        draw(a,r.Value,r.LineStyle,r.Label,'Color',r.Color,'LineWidth',max(2,r.LineWidth), ...
            'LabelOrientation',r.LabelOrientation,'LabelVerticalAlignment',r.LabelVerticalAlignment, ...
            'LabelHorizontalAlignment',r.LabelHorizontalAlignment, ...
            'FontName',v.ui,'FontSize',17*v.scale);
    end
end
