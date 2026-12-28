function fig = grids_lab(number,visibility)
% 输入 grids_lab 或 grids_lab(6)，在“选清单”中选择一段，单击“运行本例”。
% 右栏以原数组排表，或按原图对象的数据重绘。突出格、颜色和辅助标记供读图。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive,mustBeLessThanOrEqual(number,18)} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    notes = {
        '第 2 行第 3 列对应横向 7 mm、纵向 5 mm。这个位置记录的温度是 32 °C。'
        '第 2 行的纵坐标都是 8，第 3 列的横坐标都是 6。交点对应 6 V 和 8 Ω。'
        '两个方向共用数列。交换行列下标后，两个突出格中的横、纵坐标也交换了位置。'
        '深绿格取自同一序号，恰是 pair 的三个结果。另外六格来自不同序号的交叉组合。'
        '逐格计算电压的平方除以电阻。第 2 行第 3 列用 6 V 和 8 Ω 算得 4.5 W。'
        '网格线在顶点相交。红点标出第 2 行第 3 列，坐标是 6 V、8 Ω、4.5 W。'
        '同一组顶点围成的格子有了填色。用回显核对红点对应的功率仍为 4.5 W。'
        '横坐标取第 3 项，纵坐标取第 2 项。高度仍取三行四列功率表的第 2 行第 3 列。'
        '省去坐标后，3 和 2 是列号与行号。4.5 W 仍在原格，两个轴已不表示电压和电阻。'
        '本例选出 8 个高度。16 W 只在角点达到，按肉眼看到的线条数不出全部高度。'
        '标量 2 指定高度的个数。对照回显，两个高度分别为 5.5 W 和 10.75 W。'
        '三个高度分别列在上方。4 W 的线通过 4 V、4 Ω 和 8 V、16 Ω 两组输入。'
        '红圈标出 8 Ω 处的交点。读图得 5.6 V，代回公式得 3.92 W，和 4 W 有差别。'
        '同为 2 mm 高度。竖线占 3 列顶点。闭合线有 4 个不同位置，首尾重复，共占 5 列顶点。'
        '选定的 20 W 超过表中最大值 16 W。坐标轴内没有等高线，isempty(M) 返回真。'
        '横轴从第 1 列到第 4 列。4 W 这条线的横坐标从 2 到 4，表示列位置。'
        '转置后按电阻分行。原表第 2 行第 3 列为 1，转正后这里是 4.5，与手算相符。'
        '6 V 和 1 mF、2 V 和 3 mF 都给出 6 mC。两组输入落在同一条等高线上。'
    };
    fig = graphics_frame(number,visibility,'8.5　网格与曲面','grids85.m', ...
        @grids_case,@drawGrid,notes);
    heading = findobj(fig,'Text','4　核对图形对象');
    heading.Text = '4　核对坐标与读数';
end

function state = drawGrid(v,n,p,~)
    switch p.Type
        case 'table'
            showTable(v,n,p)
        case 'surface'
            showSurface(v,n,p)
        case 'contour'
            showContour(v,n,p)
    end
    state = '已运行';
end

function showTable(v,n,p)
    titles = {'横向和纵向位置 (mm)　温度 (°C)','横向　电压 (V)　　 纵向　电阻 (Ω)', ...
        '横向和纵向位置 (mm)','电压 (V)　电阻 (Ω)　功率 (W)','电压 (V)　电阻 (Ω)　功率 (W)'};
    v.titleBox([982 642 557 49],titles{n})
    [rows,cols] = size(p.XData);
    w = 478/cols;
    h = 345/rows;
    boxText(v,[980 552 75 53],'行',v.navy,v.white);
    for j = 1:cols
        boxText(v,[1055+(j-1)*w 552 w 53],sprintf('第 %d 列',j),v.navy,v.white);
    end
    for i = 1:rows
        y = 549-i*h;
        boxText(v,[977 y 78 h],sprintf('%d',i),v.navy,v.white);
        for j = 1:cols
            region = [1055+(j-1)*w y w-4 h-4];
            mark = (i==2 && j==3) || (n==3 && i==3 && j==2);
            if n==4, mark = i==j; end
            txt = sprintf('(%g, %g)',p.XData(i,j),p.YData(i,j));
            if ~isempty(p.ZData)
                txt = sprintf('%s\n%g',txt,p.ZData(i,j));
            end
            if mark
                cellLabel = boxText(v,region,txt,v.white,'#006961');
            else
                cellLabel = boxText(v,region,txt,v.navy,'#EBF2F7');
            end
            cellLabel.UserData = [i j];
        end
    end
    key = '(横坐标, 纵坐标)';
    if n==1
        key = '上排　(横坐标, 纵坐标)　　下排　温度';
    elseif ~isempty(p.ZData)
        key = '上排　(电压, 电阻)　　下排　功率';
    end
    boxText(v,[978 123 562 61],key,v.navy,v.white);
end

function label = boxText(v,rect,txt,fg,bg)
    label = v.label(rect,txt,26,fg,bg);
    label.HorizontalAlignment = 'center';
    label.Tag = 'result';
end

function showSurface(v,n,p)
    a = axes(v.graph);
    if strcmp(p.EdgeColor,'flat')
        h = mesh(a,p.XData,p.YData,p.ZData,p.CData);
        h.LineWidth = 2.2;
        title = '网格线着色　　高度为功率';
    else
        h = surf(a,p.XData,p.YData,p.ZData,p.CData);
        h.LineWidth = 1.3;
        title = '曲面填色　　高度为功率';
    end
    v.titleBox([982 642 557 49],title)
    % 略抬高视点，使后排顶点可见。白底避开浅黄的线条。
    view(a,[-36 53])
    colors = parula(256);
    colormap(a,colors(1:191,:))
    setupAxes(v,a,n,p)
    zlabel(a,'功率 (W)')
    zlim(a,p.ZLim)
    % 在同一格标上读数位置。对象可能存的是坐标向量，也可能是完整网格。
    if isvector(p.XData)
        x = p.XData(3);
        y = p.YData(2);
    else
        x = p.XData(2,3);
        y = p.YData(2,3);
    end
    % 按图元次序把读数点置于曲面上方，不改动它的空间坐标。
    a.SortMethod = 'childorder';
    line(a,x,y,p.ZData(2,3),'Marker','o','MarkerSize',15,'LineStyle','none', ...
        'MarkerFaceColor','#CF2318','Color','white','LineWidth',1.7,'Tag','guide')
    if n==17, zticks(a,0:3:9); else, zticks(a,0:4:16); end
end

function showContour(v,n,p)
    a = axes(v.graph);
    heights = p.LevelList;
    % 标量会被解释成要选的高度个数。单个指定高度须写成重复的一对。
    if isscalar(heights), heights = [heights heights]; end
    [~,h] = contour(a,p.XData,p.YData,p.ZData,heights);
    h.LineWidth = 3;
    grid(a,'on')
    a.GridAlpha = 0.10;
    setupAxes(v,a,n,p)
    colors = [0.07 0.24 0.72; 0.01 0.48 0.28; 0.79 0.18 0.04];
    if n==10
        palette = parula(256);
        colormap(a,palette(1:191,:))
        caption = '自动选择高度　　功率 (W)';
    elseif n==11 || n==12
        % 两例的高度均匀分布。用同一顺序给线条和数值着色。
        count = numel(heights);
        colormap(a,colors(1:count,:))
        for j = 1:count
            w = 556/count;
            txt = sprintf('%g W',heights(j));
            boxText(v,[982+(j-1)*w 642 w 49],txt,v.white,colors(j,:));
        end
        return
    else
        colormap(a,colors(1,:))
        unit = 'W';
        if n==14, unit = 'mm'; end
        if n==18, unit = 'mC'; end
        caption = sprintf('指定高度　%g %s',heights(1),unit);
    end
    v.titleBox([982 642 557 49],caption)
    if n==13
        % 这一例只有一段线。从轮廓矩阵取交点，不另外求一遍解析解。
        u = p.ContourMatrix(1,2:end);
        r = p.ContourMatrix(2,2:end);
        line(a,u(r==8),8,'Marker','o','Color','#C82513','MarkerSize',13, ...
            'LineWidth',2.5,'LineStyle','none','Tag','guide')
        xticks(a,[2 4 u(r==8) 8])
    elseif n==14
        xticks(a,[0 1 3 5 7 9])
    end
end

function setupAxes(v,a,n,p)
    a.Toolbar.Visible = 'off';
    a.Tag = 'result';
    set(a,'FontUnits','pixels','FontSize',24*v.scale,'FontName',v.ui, ...
        'LineWidth',1.1,'Units','pixels','OuterPosition',v.box([9 3 585 515]))
    xlim(a,p.XLim)
    ylim(a,p.YLim)
    xticks(a,unique(p.XData))
    yticks(a,unique(p.YData))
    switch n
        case {9,16}
            xlabel(a,'列号')
            ylabel(a,'行号')
        case 14
            xlabel(a,'横向位置 (mm)')
            ylabel(a,'纵向位置 (mm)')
        case 18
            xlabel(a,'电压 (V)')
            ylabel(a,'电容 (mF)')
        otherwise
            xlabel(a,'电压 (V)')
            ylabel(a,'电阻 (Ω)')
    end
end
