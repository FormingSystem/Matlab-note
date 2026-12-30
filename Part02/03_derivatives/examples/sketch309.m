function out = sketch309(n)
% sketch309(1) 显示第 1 张示意图。1～4 对应课文，5～10 对应练习。
% 坐标用 16 × 9 的图纸单位。各图按相同比例缩放横、纵距离，箭头只表示方向。
% SPDX-License-Identifier: Apache-2.0
    arguments
        n (1,1) double {mustBeInteger,mustBeInRange(n,1,10)} = 1
    end
    titles = {'梯长固定时，哪两条边在变？','倒圆锥中的水面与水深', ...
              '两辆小车向交点运动','从道路的垂线量跟踪角', ...
              '雷达站、飞机和地面投影','球珠的过心截面', ...
              '从灯脚和从板底量到影尖','两船同时刻的位置', ...
              '蓄水池的纵截面','定滑轮两侧的直绳'};
    refs = {'梯子','圆锥水箱','交叉轨道','转轴跟踪', ...
            'R13','R14','R15','R16','R30','R44'};
    ink = [20 46 72]/255;
    muted = [67 90 111]/255;
    blue = [16 87 168]/255;
    teal = [0 115 109]/255;
    rust = [183 61 23]/255;
    pale = [224 240 255]/255;
    fig = figure('Name',titles{n},'NumberTitle','off','Color','white', ...
        'WindowStyle','normal','Units','pixels','Position',[40 40 1280 720], ...
        'PaperUnits','inches','PaperPosition',[0 0 16 9],'Tag','sketch309');
    if nargout>0, out = fig; end
    ax = axes(fig,'Position',[0 0 1 1],'XLim',[0 16],'YLim',[0 9], ...
        'Visible','off','DataAspectRatio',[1 1 1],'NextPlot','add');
    ax.Toolbar.Visible = 'off';
    label([0.55 8.31],titles{n},ink,30,'left','bold')
    label([15.48 8.3],['3.9　' refs{n}],blue,21,'right','bold')
    segment([0.55 7.68;15.45 7.68],blue,2)
    fillShape([9.7 0.54;15.49 0.54;15.49 7.18;9.7 7.18],[242 247 252]/255)
    switch n
        case 1
            O = [2.9 1.56];
            B = O+0.62*[6 0];
            T = O+0.62*[0 8];
            fillShape([O;B;T],pale)
            segment([2.9 7.11;O;8.91 1.56],ink,4)
            squareAt(O,[1 1])
            model([T;B],blue)
            dot(T); dot(B)
            label([5.76 4.28],'L = 10 m',blue)
            label([4.76 1.08],'x = 6 m',ink)
            label([3.28 3.62],'y',ink)
            arrow([2.38 6.52],[2.38 5.0])
            arrow(B+[0.24 0],B+[2.02 0])
            label([1.52 6.21],'梯顶',rust)
            label([7.71 2.02],'梯脚',rust)
            guide('墙角是原点','x 向右量，y 向上量。', ...
                  '同一时刻','梯脚以 0.4 m/s 向右移。', ...
                  '读方向','梯顶沿墙移动，梯长不变。')
        case 2
            O = [4.82 1.13];
            top = O+0.85*[-3 6;3 6];
            water = O+0.85*[-1 2;1 2];
            fillShape([O;water],[173 225 244]/255)
            model([top(1,:);O;top(2,:)],ink)
            segment(top,muted,2,'--')
            mid = mean(top);
            segment([O;mid],muted,2,'--')
            segment([mid;top(2,:)],blue,4)
            segment(water,teal,2,'-','water')
            segment([mean(water);water(2,:)],teal,5,'-','radius')
            dot(mean(water))
            label([6.1 6.73],'R = 3 m',blue)
            label([5.25 3.29],'r',teal)
            segment([1.55 1.13;O],muted,1.4,'--')
            segment([1.55 2.83;water(1,:)],muted,1.4,'--')
            segment([O;8.37 1.13],muted,1.4,'--')
            segment([top(2,:);8.37 6.23],muted,1.4,'--')
            measure([1.74 1.13],[1.74 2.83])
            measure([8.14 1.13],[8.14 6.23])
            label([2.8 1.97],'h = 2 m',teal)
            label([7.24 3.94],'H = 6 m',ink)
            arrow([4.38 3.11],[4.38 4.66])
            guide('固定的箱壁','R 和 H 给出整只水箱的尺寸。', ...
                  '水面在上升','r 是当前水面半径。', ...
                  '水与水箱共用一个锥顶','水深 h 从锥顶量到水面。')
        case 3
            O = [3.1 5.78];
            A = O+1.14*[3 0];
            B = O+1.14*[0 -4];
            fillShape([O;A;B],pale)
            arrow([1.2 O(2)],[8.65 O(2)],ink)
            arrow([O(1) 0.66],[O(1) 7.02],ink)
            label([8.65 5.32],'x (m)',ink)
            label([3.4 6.93],'y (m)',ink,21,'left')
            squareAt(O,[1 -1])
            model([A;B],blue)
            dot(A); dot(B)
            label([2.74 6.12],'O',ink)
            label([7.32 6.16],'A (3, 0)',ink)
            label([1.78 1.22],'B (0, −4)',ink)
            label([5.36 3.32],'s',blue)
            arrow([6.35 6.26],[4.63 6.26])
            arrow([2.7 1.8],[2.7 3.88])
            guide('轨道交点 O','向右为 x 正向，向上为 y 正向。', ...
                  '小车 A 向左','横坐标每秒减小 2 m。', ...
                  '小车 B 向上','纵坐标每秒增大 2 m。')
        case 4
            P = [2.94 1.16];
            F = P+1.14*[0 4];
            T = P+1.14*[3 4];
            fillShape([P;F;T],pale)
            segment([1 5.72;9 5.72],ink,4)
            model([F;P;T],blue)
            squareAt(F,[1 -1])
            dot(P); dot(T)
            label([1.94 1.16],'转轴',ink)
            label([2.5 6.17],'垂足',ink)
            label([6.36 6.15],'目标',ink)
            label([1.94 3.54],'a = 4 m',blue)
            label([4.53 6.14],'x = 3 m',ink)
            arrow([6.6 5.72],[8.61 5.72])
            u = linspace(pi/2,atan2(4,3),61)';
            ring = P+1.58*[cos(u) sin(u)];
            segment(ring,rust,3,'-','turn')
            tip(ring(end-1,:),ring(end,:),rust)
            label([3.58 3.26],'θ',rust,26)
            guide('俯视图','目标沿直路向右移动。', ...
                  '位置与速度','此刻 x = 3 m，速度 1.5 m/s。', ...
                  '角度的正方向','从垂线向顺时针方向量 θ。')
        case 5
            O = [1.52 1.74];
            F = O+1.42*[4 0];
            P = O+1.42*[4 3];
            fillShape([O;F;P],pale)
            segment([0.74 1.74;8.93 1.74],ink,3)
            segment([F;P],teal,3,'--')
            squareAt(F,[-1 1])
            model([O;P],blue)
            dot(O); dot(F); dot(P)
            label([1.49 1.27],'O',ink)
            label([7.23 1.27],'F',ink)
            label([7.21 6.51],'P',ink)
            label([4.33 1.24],'x',ink)
            label([4.13 4.39],'s',blue)
            label([7.97 3.88],'3 km',teal)
            arrow([7.46 6],[9.02 6])
            guide('飞机 P 已越过雷达站 O','水平速度为 450 km/h。', ...
                  '从地面量','x 是 O 到垂足 F 的距离。', ...
                  '沿视线量','雷达读到的斜距是 s。')
        case 6
            O = [4.78 3.92];
            u = linspace(0,2*pi,181)';
            C = O+2.34*[cos(u) sin(u)];
            fillShape(C,pale)
            model(C,blue)
            segment([C(91,:);C(1,:)],ink,3,'-','diameter')
            segment([O;C(25,:)],teal,3,'-','radius')
            dot(O)
            label(O+[0 -0.54],'D',ink,25)
            label(O+[0.41 1.13],'r',teal,25)
            arrow([1.04 3.92],[2.24 3.92])
            arrow([8.52 3.92],[7.32 3.92])
            guide('直径 D','从一侧穿过球心量到另一侧。', ...
                  '半径 r','从球心量到球面。', ...
                  '溶解过程中','两端都向球心移动。')
        case 7
            O = [1.56 1.71];
            L = O+0.92*[0 4.8];
            B = O+0.92*[6 0];
            T = O+0.92*[6 1.2];
            P = O+0.92*[8 0];
            fillShape([O;L;P],[255 246 215]/255)
            fillShape([B;T;P],[211 221 234]/255)
            segment([O;P],ink,3)
            segment([O;L],ink,5,'-','lamp')
            segment([B;T],teal,6,'-','board')
            segment([B;P],teal,5)
            model([L;T;P],blue)
            dot(L); dot(T); dot(P)
            label(L+[0 0.46],'L',ink)
            label(T+[-0.15 0.55],'T',ink)
            label([1.56 1.29],'O',ink)
            label([7.08 1.29],'B',ink)
            label([8.92 1.29],'P',ink)
            label([4.33 1.29],'x',ink)
            label([8 1.29],'ℓ',teal)
            measure([1.56 0.65],[8.92 0.65])
            label([5.25 0.65],'s',ink,22,'center','bold','white')
            arrow([7.37 2.82],[8.69 2.82])
            guide('光线从 L 经过 T 到达 P','灯高 4.8 m，板高 1.2 m。', ...
                  '挡板向右移动','B 是板底，P 是影尖。', ...
                  '测量起点','s 从 O 量起，影长 ℓ 从 B 量起。')
        case 8
            O = [8.11 1.84];
            A0 = O+0.11*[-60 0];
            A = O+0.11*[-24 0];
            B = O+0.11*[0 32];
            fillShape([A;B;O],pale)
            segment([A0;O;B],ink,3)
            model([A;B],blue)
            dot(A0); dot(A); dot(B)
            squareAt(O,[-1 1])
            label(A0+[0 -0.55],'甲 10:00',muted)
            label(A+[-0.32 -0.55],'甲 12:00',ink)
            label(B+[0 0.47],'乙 12:00',ink)
            label(O+[0 -0.55],'O',ink)
            label(O+[-0.47 1.43],'y',ink)
            label(O+[-1.32 -0.47],'x',ink)
            label([6.31 3.99],'s',blue)
            arrow([2.77 2.34],[4.55 2.34])
            arrow([8.58 3.17],[8.58 5.36])
            label([3.62 2.82],'东',rust)
            label([8.59 2.6],'北',rust)
            guide('10:00','乙位于 O，甲在其西侧 60 km。', ...
                  '12:00','x、y 是两船分别到 O 的距离。', ...
                  '斜边 s','连接同一时刻的两船位置。')
        case 9
            % 纵剖面以深底为零。两条斜坡的水平投影是 2 m 和 6 m。
            base = [1.58 2.72];
            k = 0.56;
            wall = [0 3;0 2;2 0;6 0;12 2;13 2;13 3];
            water = [1 1;2 0;6 0;9 1];
            fillShape(base+k*water,[173 225 244]/255)
            model(base+k*wall,ink)
            segment(base+k*water([1 4],:),teal,4,'-','water')
            segment(base+k*[0 3;13 3],muted,1.5,'--')
            for y = [0 2 3]
                segment(base+k*[-0.25 y;0 y],muted,1.5)
                label(base+k*[-0.45 y],sprintf('%d m',y),muted,19,'right')
            end
            x = [0 2 6 12 13];
            for j=1:5
                a = base+k*[x(j) wall(j+1,2)];
                segment([a;a(1) 1.65],muted,1.25,'--')
                if j>1
                    label([base(1)+k*mean(x(j-1:j)) 1.34], ...
                        sprintf('%d m',x(j)-x(j-1)),ink,19)
                end
            end
            label([5.17 0.76],'各段的水平投影',muted,19)
            measure(base+[2.1 0],base+[2.1 k])
            label(base+[2.52 k/2],'h',ink,20)
            arrow([4.38 6.45],[4.38 3.79])
            label([4.7 5.78],'净流入',rust,21,'left')
            guide('左侧数字为高度','从深区底面向上量。', ...
                  '水面与两坡相交','水深 h = 1 m，池宽为 4 m。', ...
                  '浅底平段','浅底比深底高 2 m。')
        case 10
            Q = [4.28 1.89];
            A = Q+0.04*[-50 0];
            B = Q+0.04*[90 0];
            P = Q+0.04*[0 120];
            fillShape([A;P;B],pale)
            segment([0.84 1.89;9.17 1.89],ink,3)
            segment([P;Q],muted,2,'--','height')
            squareAt(Q,[1 1])
            model([A;P;B],blue)
            dot(P); dot(A); dot(B)
            label(P+[0 0.44],'P',ink)
            label(Q+[0 -0.46],'Q',ink)
            label(A+[0 -0.46],'A',ink)
            label(B+[0 -0.46],'B',ink)
            label(Q+[-1 -0.46],'x',ink)
            label(Q+[1.8 -0.46],'y',ink)
            label([2.8 4.6],'a',blue)
            label([6.63 4.42],'b',blue)
            arrow([2.16 2.34],[0.93 2.34])
            arrow([7.19 2.34],[5.81 2.34])
            guide('P 正对导轨上的 Q','PQ = 120 cm。', ...
                  '两段直绳','a = AP，b = PB。', ...
                  '两段水平距离','x 从 Q 向左量，y 从 Q 向右量。')
    end

    function guide(varargin)
        for jg = 1:3
            yg = 6.48-2.10*(jg-1);
            label([10.12 yg],varargin{2*jg-1},blue,21,'left','bold')
            label([10.12 yg-0.72],varargin{2*jg},ink,21,'left')
        end
    end

    function label(p,s,c,sz,align,weight,bg)
        if nargin<4, sz = 23; end
        if nargin<5, align = 'center'; end
        if nargin<6, weight = 'normal'; end
        if nargin<7, bg = 'none'; end
        text(ax,p(1),p(2),s,'Interpreter','none','FontName','Microsoft YaHei', ...
            'FontSize',sz,'FontWeight',weight,'Color',c,'BackgroundColor',bg, ...
            'HorizontalAlignment',align,'VerticalAlignment','middle','Tag','caption')
    end

    function model(p,c)
        segment(p,c,4,'-','model')
    end

    function segment(p,c,w,style,tag)
        if nargin<4, style = '-'; end
        if nargin<5, tag = ''; end
        line(ax,p(:,1),p(:,2),'Color',c,'LineWidth',w,'LineStyle',style,'Tag',tag)
    end

    function fillShape(p,c)
        patch(ax,p(:,1),p(:,2),c,'EdgeColor','none')
    end

    function squareAt(p,sgn)
        segment(p+0.24*sgn.*[1 0;1 1;0 1],muted,1.5)
    end

    function dot(p)
        line(ax,p(1),p(2),'Marker','o','MarkerSize',10,'Color',ink,'MarkerFaceColor',ink)
    end

    function arrow(a,b,c)
        if nargin<3, c = rust; end
        segment([a;b],c,3,'-','arrow')
        tip(a,b,c)
    end

    function tip(a,b,c)
        e = 0.20*(b-a)/norm(b-a);
        side = 0.44*[-e(2) e(1)];
        fillShape([b;b-e+side;b-e-side],c)
    end

    function measure(a,b)
        segment([a;b],muted,2)
        tip(a,b,muted)
        tip(b,a,muted)
    end
end
