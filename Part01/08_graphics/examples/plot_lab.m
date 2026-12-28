function fig = plot_lab(number,visibility)
% 输入 plot_lab 或 plot_lab(19)，选择清单，单击“运行本例”。
% 读回每条线的坐标和样式。右栏的单位、编号和读数辅助线由教学图窗添加。
% SPDX-License-Identifier: Apache-2.0
    arguments
        number (1,1) double {mustBeInteger,mustBePositive,mustBeLessThanOrEqual(number,20)} = 1
        visibility (1,:) char {mustBeMember(visibility,{'on','off'})} = 'on'
    end
    notes = {
        '只给一列电压，三个横坐标依次为 1、2、3。第二个点的纵坐标为 1 V。'
        '横坐标换成 0、1、4 ms。第一个间隔为 1 ms，第二个为 3 ms，电压顺序不变。'
        '三个时刻，两个读数。仅凭长度无法判断少了哪一笔。先核对记录，再取成对的时刻和电压。'
        '回显首行是 2 和 3。两条线各有三个点，h(1) 取第一列，h(2) 取第二列。'
        '转置后有两行三列。每条线连接原表同一行的两路电压，横坐标 1 和 2 代表通道。'
        't 含三个时刻，和 U 的行数相等。两条线共用 t，每列电压画一条线。'
        '转置后，三个时刻与列数相等。每一行画一条线，仍可在 1 ms 处读到 4 V 和 1 V。'
        '三个时刻同时匹配行数和列数。h(2) 取第二列 [3 1 5]，第二行是 [4 1 8]。'
        '沿纵轴读时间。第二条线的末点为 (5, 4)，表示 4 ms 时电压为 5 V。'
        'h(1) 的第二个点在 1 ms，h(2) 的第二个点在 2 ms。每条线使用自己这一列的时刻。'
        '先从 0 ms 连到 4 ms，再折回 1 ms。回显中的 none 表示没有点标记。'
        '三个空心圆之间没有连线。仅从这三个圆的位置，无法分辨程序先画哪一个。'
        'r 指定红色，-- 指定虚线，o 指定圆圈。回显最后一行是这条线的 RGB 值。'
        '对象保存了 (4, 5)。只有一个点，画不出线段，Marker 又是 none，图中看不到这个点。'
        '坐标仍是 (4, 5)。这次用空心圆标出它，即使没有线段也能看见这个点。'
        'Marker 和 LineWidth 各带一个值。点标记为圆圈，连线为实线，线宽为 2 磅。'
        '与【16】比较。改用等号写名称值参数，三个属性值和图上的折线都不变。'
        '两条线的线宽都是 2 磅。标记原来都是 6 磅，最后只把 h(2) 的方框改为 10 磅。'
        'x = 0.5 时，虚线的高度为 0.5，那里没有采样点。实线的第六个点在这里，高度为 0.25。'
        '两条线各有四个点。7 ms 时第一路为 8 mA，第二路为 3 mA，与原表末列一致。'
    };
    fig = graphics_frame(number,visibility,'8.2　plot 的用法','plot82.m', ...
        @plot_case,@drawPlot,notes);
end

function state = drawPlot(view,n,curves,~)
    if isempty(curves)
        view.titleBox([982 642 557 49],'没有生成曲线')
        view.titleBox([1000 500 520 70],'t　3 个时刻　　0　1　4')
        view.titleBox([1000 398 520 70],'y　2 个读数　　3　1')
        view.titleBox([1000 218 520 70],'横坐标和纵坐标的个数不同')
        state = '已捕获错误';
        return
    end
    a = axes(view.graph,'Units','pixels','Position',view.box([134 98 421 398]), ...
        'FontUnits','pixels','FontName',view.ui,'FontSize',25*view.scale, ...
        'Tag','result','LineWidth',1.2,'Box','on');
    a.Toolbar.Visible = 'off';
    for j = 1:numel(curves)
        % 只在教学图窗中放大默认细线和小标记。属性对照【16～19】原样显示。
        p = curves(j);
        if n<=15 || n==20
            if p.LineWidth==0.5, p.LineWidth = 1.8; end
            if p.MarkerSize==6, p.MarkerSize = 10; end
        end
        line(a,p.XData,p.YData,'LineStyle',p.LineStyle,'Marker',p.Marker, ...
            'Color',p.Color,'LineWidth',p.LineWidth,'MarkerSize',p.MarkerSize, ...
            'Tag','sample','UserData',j);
    end
    if n==19
        showSquare(view,a,curves)
    else
        showMeasurements(view,a,curves,n)
    end
    state = '已运行';
end

function showMeasurements(view,a,curves,n)
    if isscalar(curves)
        heading = sprintf('h　%d 个坐标对',numel(curves.XData));
    else
        heading = sprintf('%d 条线　每条 %d 个点',numel(curves),numel(curves(1).XData));
        if n==18, heading = 'h(1)　3 个点　　 h(2)　2 个点'; end
    end
    view.titleBox([982 642 557 49],heading)
    x = unique([curves.XData]);
    y = unique([curves.YData]);
    dx = max(1,x(end)-x(1));
    dy = max(1,y(end)-y(1));
    extra = numel(curves)>1;
    xlim(a,[x(1)-0.10*dx x(end)+(0.10+0.26*extra)*dx])
    ylim(a,[y(1)-0.12*dy y(end)+(0.12+0.12*(n==9))*dy])
    xticks(a,x)
    yticks(a,y)
    if isscalar(x)
        xlim(a,x+[-1 1])
        xticks(a,x+(-1:1))
    end
    if isscalar(y)
        ylim(a,y+[-1 1])
        yticks(a,y+(-1:1))
    end
    grid(a,'on')
    a.GridAlpha = 0.07;
    xname = '时间 (ms)';
    yname = '电压 (V)';
    if n==1 || n==4
        xname = '样本序号';
    elseif n==5
        xname = '通道序号';
    elseif n==9
        xname = '电压 (V)';
        yname = '时间 (ms)';
    elseif n==20
        yname = '电流 (mA)';
    end
    xlabel(a,xname)
    ylabel(a,yname)
    if isscalar(curves) && strcmp(curves.LineStyle,'none')
        % 只画圆圈时用文字指向样本，不额外连线。
        for j = 1:numel(curves.XData)
            tx = curves.XData(j);
            ty = curves.YData(j);
            if tx>mean(a.XLim)
                txt = sprintf('(%g, %g)  →',tx,ty);
                align = 'right';
                tx = tx-0.055*dx;
            else
                txt = sprintf('←  (%g, %g)',tx,ty);
                align = 'left';
                tx = tx+0.055*dx;
            end
            text(a,tx,ty,txt,'FontUnits','pixels','FontSize',25*view.scale, ...
                'FontWeight','bold','Color',view.navy,'Tag','annotation', ...
                'HorizontalAlignment',align);
        end
    end
    if extra
        % 用末点给线编号，即使在黑白纸面上也能识别。
        for j = 1:numel(curves)
            tx = curves(j).XData(end)+0.055*dx;
            ty = curves(j).YData(end);
            if n==9
                tx = curves(j).XData(end)-0.075*dx;
                ty = ty+0.122*dy;
            elseif n==18 && j==2
                tx = curves(j).XData(end)-0.14*dx;
                ty = ty+0.10*dy;
            end
            text(a,tx,ty,sprintf('h(%d)',j),'FontWeight','bold', ...
                'FontUnits','pixels','FontSize',24*view.scale,'Color',view.navy, ...
                'Tag','number','UserData',j);
        end
    end
end

function showSquare(view,a,curves)
    view.titleBox([982 642 557 49],'h(1)　步长 1　　 h(2)　步长 0.1')
    a.Position = view.box([38 30 506 475]);
    a.XAxisLocation = 'origin';
    a.YAxisLocation = 'origin';
    a.XColor = view.navy;
    a.YColor = view.navy;
    a.Box = 'off';
    xlim(a,[-0.20 1.18])
    ylim(a,[-0.15 1.20])
    xticks(a,[0.5 1])
    yticks(a,[0.25 0.5 1])
    % 箭头和辅助线有单独的标记，不能计入 plot 返回的曲线。
    line(a,a.XLim(2),0,'Marker','>','MarkerSize',12*view.scale,'MarkerFaceColor',view.navy, ...
        'Color',view.navy,'Tag','guide','Clipping','off');
    line(a,0,a.YLim(2),'Marker','^','MarkerSize',12*view.scale,'MarkerFaceColor',view.navy, ...
        'Color',view.navy,'Tag','guide','Clipping','off');
    place(a.XLim(2)+0.05,0,'x','left')
    place(0.045,a.YLim(2),'y','left')
    place(-0.035,-0.065,'0','right')
    x = 0.5;
    coarse = interp1(curves(1).XData,curves(1).YData,x);
    fine = curves(2).YData(curves(2).XData==x);
    line(a,[x x],[fine coarse],'LineStyle',':','Color',view.navy,'LineWidth',2,'Tag','guide')
    place(x-0.04,coarse+0.12,sprintf('h(1)   %g',coarse),'right')
    place(x+0.12,fine-0.01,sprintf('h(2)   %g',fine),'left')

    function place(xpos,ypos,txt,alignment)
        text(a,xpos,ypos,txt,'FontUnits','pixels','FontSize',26*view.scale, ...
            'FontWeight','bold','Color',view.navy,'HorizontalAlignment',alignment, ...
            'Tag','annotation');
    end
end
