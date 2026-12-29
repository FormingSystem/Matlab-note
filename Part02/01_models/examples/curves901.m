%% 【01】 下臂能调到哪里
fig = figure;
ax = axes(fig);
V = @(R) 5*R./(1000+R);
h = fplot(ax,V,[0 2000],'b-',LineWidth=3);
hold(ax,'on')
plot(ax,[0 1500 2000],V([0 1500 2000]), ...
    'o',MarkerSize=10,MarkerFaceColor='#CE510C')
hold(ax,'off')
style901(ax,'下臂电阻与分压节点电压','R (Ω)','V (V)', ...
    [-170 2380],[-0.5 4.3],0:500:2000,0:4)
disp(h.XRange)
disp(xlim(ax))
disp(V(4000))

%% 【02】 两个端点之间的折线与曲线
fig = figure;
ax = axes(fig);
f = @(x) x.^2;
x = [0 1 2];
a = plot(ax,x,f(x),'o--',Color='#BE4B0B',LineWidth=3,MarkerSize=10);
hold(ax,'on')
b = fplot(ax,f,[0 2],'b-',LineWidth=3,MeshDensity=31);
plot(ax,[0.5 0.5],[0.25 0.5],'ko',MarkerSize=10,LineWidth=2)
hold(ax,'off')
style901(ax,'同样经过三个点，中间的值相同吗？','x','y', ...
    [-0.21 2.45],[-0.55 4.85],0:0.5:2,0:4)
legend(ax,[a b],{'plot   三点折线','fplot   平方函数'}, ...
    Location='north',Orientation='horizontal',FontSize=19)
disp(class(a))
disp(class(b))
disp([numel(a.XData) b.MeshDensity])

%% 【03】 留空、删点与连续画线
fig = figure;
ax = axes(fig);
x = -1:3;
y = (x.^2-1)./(x-1);
k = isfinite(y);
a = plot(ax,x(k),y(k),'-',Color='#C24A00',LineWidth=2.5);
hold(ax,'on')
b = plot(ax,x,y,'b.-',LineWidth=3,MarkerSize=26);
ring = plot(ax,1,2,'ko',MarkerSize=20,MarkerFaceColor='none',LineWidth=2);
hold(ax,'off')
style901(ax,'删掉无效点，折线会跨过空缺','x','y', ...
    [-1.65 3.7],[-0.62 4.78],-1:3,0:4)
legend(ax,[b a ring],{'保留 NaN','删点后连接','原式在此无值'}, ...
    Location='northwest',FontSize=19)
disp(a.XData)
disp(b.YData)

%% 【04】 从原坐标找到新坐标
fig = figure;
ax = axes(fig);
f = @(x) sqrt(x);
g = @(x) 2*f((x-3)/4)+1;
a = fplot(ax,f,[0 4],'b-',LineWidth=3);
hold(ax,'on')
b = fplot(ax,g,[3 19],'--',Color='#BC4600',LineWidth=3);
s = [0 1 4];
x = 3+4*s;
plot(ax,s,f(s),'bo',x,g(x),'rd',MarkerSize=11,LineWidth=2)
hold(ax,'off')
style901(ax,'变换前后的三组对应点','x','y', ...
    [-1.9 22],[-0.65 6.1],[0 1 3 4 7 11 15 19],0:5)
legend(ax,[a b],{'原函数 f','变换后 g'}, ...
    Location='north',Orientation='horizontal',FontSize=19)
disp([s.' f(s).' x.' g(x).'])

%% 【05】 交换横坐标和纵坐标
fig = figure;
ax = axes(fig);
a = fplot(ax,@(x) x.^2,[0 2],'b-',LineWidth=3);
hold(ax,'on')
b = fplot(ax,@sqrt,[0 4],'--',Color='#BC4600',LineWidth=3);
c = plot(ax,[0 5],[0 5],'k:',LineWidth=2);
plot(ax,2,4,'bo',4,2,'rd',LineWidth=2,MarkerSize=12)
hold(ax,'off')
span = [-0.65 5.6];
style901(ax,'只看非负的一支，再交换坐标','x','y',span,span,0:5,0:5)
lg = legend(ax,[a b c],{'平方函数','平方根函数','y = x'},FontSize=19);
lg.Units = 'normalized';
lg.Position(1:2) = [0.76 0.45];
disp([a.XRange;b.XRange])

%% 【06】 电压衰减与观测时间
fig = figure;
ax = axes(fig);
V = @(t) 4*exp(-t/2);
h = fplot(ax,V,[0 4],'b-',LineWidth=3);
hold(ax,'on')
t2 = 2*log(2);
plot(ax,[0 t2 t2],[2 2 0],'k--',LineWidth=1.8)
plot(ax,[0 t2 4],V([0 t2 4]),'o', ...
    MarkerSize=10,MarkerFaceColor='#CE510C')
hold(ax,'off')
style901(ax,'电压降到 2 V 时，经过了多少秒？','t (s)','U (V)', ...
    [-0.46 4.86],[-0.55 4.78],0:4,0:4)
disp([t2 V(t2) V(4)])

%% 【07】 D1 两个峰藏在哪儿
fig = figure;
ax = axes(fig);
f = @(x) sinpi(x).^2;
x = 0:2;
a = fplot(ax,f,[0 2],'b-',LineWidth=3);
hold(ax,'on')
b = plot(ax,x,f(x),'o--',Color='#BC4600',MarkerSize=11,LineWidth=3);
plot(ax,[0.5 1.5],f([0.5 1.5]),'bo',MarkerSize=11,LineWidth=2)
hold(ax,'off')
style901(ax,'三个整数点的值相同，区间内仍有两个峰','x','y', ...
    [-0.21 2.45],[-0.21 1.38],0:0.5:2,0:0.25:1)
legend(ax,[a b],{'函数曲线','整数点折线'}, ...
    Location='north',Orientation='horizontal',FontSize=18)
disp([x;f(x)])
