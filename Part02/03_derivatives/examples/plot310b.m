function out = plot310b(n)
% 1～4 画 U23～U26 的有向增量，5 画 U40 的三条曲线及其公切线。
% SPDX-License-Identifier: Apache-2.0
    arguments
        n (1,1) double {mustBeInteger,mustBeInRange(n,1,5)} = 1
    end
    titles = {'下降中的抛物线','向左读三次曲线','根式向左的改变量', ...
              '指数曲线向上弯','三条曲线共用一条切线'};
    ids = [23 24 25 26 40];
    ink = [20 46 72]/255;
    blue = [0 87 169]/255;
    rust = [184 61 20]/255;
    green = [0 114 99]/255;
    soft = [113 130 151]/255;
    fig = figure('Name',titles{n},'NumberTitle','off','Color','white', ...
        'WindowStyle','normal','Units','pixels','Position',[40 40 1280 720], ...
        'PaperUnits','inches','PaperPosition',[0 0 16 9],'Tag','plot310b');
    if nargout>0, out = fig; end
    ax = axes(fig,'Position',[0 0 1 1],'XLim',[0 16],'YLim',[0 9], ...
        'Visible','off','DataAspectRatio',[1 1 1],'NextPlot','add');
    ax.Toolbar.Visible = 'off';
    label(0.55,8.31,titles{n},ink,30,'left','bold')
    label(15.48,8.31,sprintf('3.10　U%d',ids(n)),blue,21,'right','bold')
    pen([0.55 15.45],[7.68 7.68],blue,2)
    patch(ax,[10.65 15.6 15.6 10.65],[0.52 0.52 7.21 7.21], ...
        [241 247 252]/255,'EdgeColor','none')
    % 图纸宽 16、高 9，X 和 Y 把题中坐标换成图纸坐标。
    Y = @(y) 1.00+1.70*y;
    if n<5
        models = {@(u) u.^2-3*u+4, @(u) 2+u-u.^3, ...
                  @(u) 1+sqrt(2*u-1), @(u) 1+exp(u-1)};
        slopes = [-1 -2 1 1];
        steps = [0.5 -0.5 -0.375 0.5];
        first = [0.32 0.37 0.50 0.23];
        last = [1.68 1.33 1.54 1.72];
        f = models{n};
        m = slopes(n);
        dx = steps(n);
        a = 1;
        b = a+dx;
        y0 = f(a);
        dy = m*dx;
        change = f(b)-f(a);
        u = sort([linspace(first(n),last(n),481) a b]);
        X = @(x) 1.05+3.7*x;
        axesWithArrows(1.05,X(0))
        for tick = [b a]
            pen([X(tick) X(tick)],[Y(0)-0.07 Y(0)+0.07],ink,1.7)
            label(X(tick),0.60,sprintf('%g',tick),ink,20)
        end
        for tick = 1:3
            pen(X(0)+[-0.07 0.07],Y([tick tick]),ink,1.7)
            label(X(0)-0.27,Y(tick),num2str(tick),ink,20)
        end
        % 水平箭头量 dx，右侧两支箭头从同一高度量到曲线和切线。
        pen(X([a a]),Y([0.34 y0]),soft,1.5,':')
        pen(X([b b]),Y([0.34 y0+max([0 change dy])]),soft,1.5,':')
        pen(X([min(a,b) 2.27]),Y([y0 y0]),soft,1.5,':')
        pen(X([b 1.89]),Y([f(b) f(b)]),blue,1.4,':')
        pen(X([b 2.27]),Y(y0+[dy dy]),rust,1.4,':')
        pen(X(u),Y(f(u)),blue,4,'-','curve')
        pen(X(u),Y(y0+m*(u-a)),rust,3,'--','tangent')
        mark(X(a),Y(y0),ink)
        mark(X(b),Y(f(b)),blue)
        mark(X(b),Y(y0+dy),rust)
        arrow([X(a) Y(0.34)],[X(b) Y(0.34)],green,'dx')
        label(X((a+b)/2),Y(0.59),'dx',green,21)
        arrow([X(1.89) Y(y0)],[X(1.89) Y(f(b))],blue,'change')
        arrow([X(2.27) Y(y0)],[X(2.27) Y(y0+dy)],rust,'dy')
        label(X(1.89),Y(y0+max(0,change)+0.27),'Δy',blue,22)
        label(X(2.27),Y(y0+max(0,dy)+0.27),'dy',rust,22)
        items = {'横向移动','沿曲线的增量','沿切线的微分'};
        values = [dx change dy];
        names = {'dx','Δy','dy'};
        colors = [green;blue;rust];
        for j = 1:3
            y = 6.47-2.13*(j-1);
            label(11.04,y,items{j},colors(j,:),22,'left','bold')
            label(11.04,y-0.76,sprintf('%s = %+.6f',names{j},values(j)),ink,21,'left')
        end
    else
        X = @(x) 4.32+14*x;
        u = sort([linspace(-0.18,0.39,601) -1/6 0 1/3]);
        curves = [(1+u).^3;exp(3*u);1+log(1+3*u);1+3*u];
        colors = [blue;green;0.54 0.19 0.64;rust];
        names = {'f','g','h','L'};
        eqs = {'f(x) = (1 + x)³','g(x) = exp(3x)','h(x) = 1 + ln(1 + 3x)','L(x) = 1 + 3x'};
        styles = {'-','-','-','--'};
        axesWithArrows(0.61,X(0))
        for tick = [-1/6 1/3]
            pen([X(tick) X(tick)],[Y(0)-0.08 Y(3.25)],soft,1.7,':')
        end
        label(X(-1/6),0.60,'−1/6',ink,20)
        label(X(1/3),0.60,'1/3',ink,20)
        for tick = 1:3
            pen(X(0)+[-0.07 0.07],Y([tick tick]),ink,1.7)
            if tick==1
                pen(X(0)+[-0.30 -0.07],Y(tick)+[0.21 0],soft,1.4)
                label(X(0)-0.48,Y(tick)+0.26,'1',ink,20)
            else
                label(X(0)-0.33,Y(tick),num2str(tick),ink,20)
            end
        end
        for j=1:4
            pen(X(u),Y(curves(j,:)),colors(j,:),3.4,styles{j},names{j})
            yp = 6.49-1.07*(j-1);
            pen([11.02 11.68],[yp yp],colors(j,:),3.4,styles{j})
            label(11.92,yp,eqs{j},ink,19,'left')
        end
        mark(X(0),Y(1),ink)
        label(11.04,2.07,'比较两条竖线处的误差',ink,20,'left','bold')
        label(11.04,1.23,'左边 f 最近，右边 h 最近。',ink,19,'left')
    end

    function axesWithArrows(left,origin)
        arrow([left 1],[10.26 1],ink,'x-axis')
        arrow([origin 1],[origin 7.25],ink,'y-axis')
        label(10.15,0.61,'x',ink,22)
        label(origin+0.32,7.14,'y',ink,22)
        label(origin-0.26,0.61,'0',ink,20)
    end

    function mark(x,y,c)
        line(ax,x,y,'Marker','o','MarkerFaceColor',c,'MarkerEdgeColor','white', ...
            'LineWidth',1,'MarkerSize',10)
    end

    function arrow(a,b,c,tag)
        tip = 0.17*(b-a)/norm(b-a);
        side = 0.45*[-tip(2) tip(1)];
        p = [b;b-tip+side;b-tip-side];
        pen([a(1) b(1)],[a(2) b(2)],c,2.6,'-',tag)
        patch(ax,p(:,1),p(:,2),c,'EdgeColor','none')
    end

    function pen(x,y,c,w,style,tag)
        if nargin<5, style = '-'; end
        if nargin<6, tag = ''; end
        line(ax,x,y,'Color',c,'LineWidth',w,'LineStyle',style,'Tag',tag)
    end

    function label(x,y,s,c,sz,align,weight)
        if nargin<6, align = 'center'; end
        if nargin<7, weight = 'normal'; end
        text(ax,x,y,s,'Interpreter','none','FontName','Microsoft YaHei','FontSize',sz, ...
            'FontWeight',weight,'Color',c,'HorizontalAlignment',align, ...
            'VerticalAlignment','middle','Tag','caption')
    end
end
