%% 【01】 两端都接近同一高度
fig = figure;
ax = axes(fig);
x = -9:0.02:9;
y = (2*x.^2-2)./(x.^2+1);
p = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
plot(ax,[-9 9],[2 2],'--',LineWidth=3)
k = abs(x)==2;
q = plot(ax,x(k),y(k),'o',Color=p.Color, ...
    MarkerFaceColor=p.Color,MarkerSize=12);
style206(ax,'两个方向，同一个高度','x','y', ...
    [-9.8 9.8],[-2.7 2.8],[-8 -6 -4 4 6 8],-2:2)
fprintf('%g %.2f\n',[q.XData;q.YData])

%% 【02】 两个方向的反正切
fig = figure;
ax = axes(fig);
x = -12:0.05:12;
p = plot(ax,x,atan(x),LineWidth=3.5);
hold(ax,'on')
b = pi/2;
plot(ax,[-12 12],[b b],'--',LineWidth=3)
plot(ax,[-12 12],[-b -b],'--',LineWidth=3)
style206(ax,'反正切的两个极限','x','y', ...
    [-13 13],[-2.3 2.3],[-10 -6 -3 3 6 10],-1:1)
k = abs(x)==12;
fprintf('%g %.6f\n',[x(k);p.YData(k)])

%% 【03】 隔开两支曲线
fig = figure;
ax = axes(fig);
x = [-5:0.01:0.98 NaN 1.02:0.01:7];
y = 2+(x-3)./(x-1).^2;
p = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
plot(ax,[1 1],[-4 3.5],'--',LineWidth=2.5)
plot(ax,[-5 7],[2 2],':',LineWidth=3)
style206(ax,'哪条线可以被穿过','x','y', ...
    [-5.6 7.7],[-4.5 4.1],[-4 -2 1 3 5],[-4 -2 1 2 3])
k = ismember(x,[-1 2 3 5]);
fprintf('%g %.3f\n',[x(k);p.YData(k)])

%% 【04】 振荡的幅度
fig = figure;
ax = axes(fig);
x = linspace(1,21,1601);
y = sin(x)./x;
p = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
plot(ax,x,1./x,'--',x,-1./x,'--',LineWidth=2.5)
t = pi/2+2*pi*(0:3);
q = plot(ax,t,sin(t)./t,'o',Color=p.Color, ...
    MarkerFaceColor=p.Color,MarkerSize=11);
style206(ax,'振荡还在，幅度怎样变化','x','y', ...
    [-1.4 23],[-1.15 1.2],4:4:20,[-1 -0.5 0.5 1])
fprintf('%.4f %.5f\n',[q.XData;q.YData])

%% 【05】 从截距和重数到草图
fig = figure;
ax = axes(fig);
x = (-210:310)/100;
y = (x+1).^2.*(x-2);
plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
k = ismember(x,[-1 0 2]);
q = plot(ax,x(k),y(k),'o',Color='#B34813', ...
    MarkerSize=12,MarkerFaceColor='#B34813');
style206(ax,'同样是零点，一处折回，一处穿过','x','y', ...
    [-2.5 3.4],[-5.6 5.5],[-2 1 3],[-4 2 4])
fprintf('%g %g\n',[q.XData;q.YData+0])

%% 【06】 进入目标带
fig = figure;
ax = axes(fig);
x = -6:0.01:6;
y = 2-4./(1+x.^2);
p = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
plot(ax,[-6 6],[1.5 1.5],'--',LineWidth=2.5)
plot(ax,[-6 6],[2.5 2.5],'--',LineWidth=2.5)
a = sqrt(7);
assert(p.YData(601)==-2)
q = plot(ax,a,1.5,'o',MarkerSize=12, ...
    MarkerFaceColor='#A64009',Color='#A64009');
style206(ax,'过了哪一点，偏差始终小于 0.5','x','y', ...
    [-6.8 6.8],[-2.7 3.3],[-5 -3 3 5],[-2 -1 1.5 2.5])
fprintf('%.6f %.2f\n',[q.XData;q.YData])

%% 【07】 从两支曲线读到实点
fig = figure;
ax = axes(fig);
x = [(-800:199)/100 NaN (201:800)/100];
y = 2+3./(x-2).^2;
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
plot(ax,[-8 -0.5 NaN 0.5 8],2*ones(1,5),'--',LineWidth=2.4)
p = plot(ax,2,1,'o',Color=l.Color,MarkerFaceColor=l.Color,MarkerSize=13);
style206(ax,'两条曲线之间的实点','x','y', ...
    [-8.7 8.7],[-1.2 7.7],-8:2:8,0:7)
k = abs(x-2)==1;
fprintf('%g %g\n',[l.XData(k);l.YData(k)])
fprintf('%g %g\n',[p.XData;p.YData])

%% 【08】 沿三个分支各读一点
fig = figure;
ax = axes(fig);
u = (-900:-301)/100;
v = (-299:299)/100;
w = (301:900)/100;
x = [u NaN v NaN w];
y = [2+1./(u+3).^2 NaN 1+9./(9-v.^2) NaN -2-1./(w-3)];
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
plot(ax,[-9 -3 NaN 3 9],[2 2 NaN -2 -2],'--',LineWidth=2.4)
style206(ax,'横轴上有两处断口','x','y', ...
    [-9.8 9.8],[-6.8 6.8],-9:3:9,-6:2:6)
k = ismember(x,[-4 0 4]);
fprintf('%g %g\n',[l.XData(k);l.YData(k)])

%% 【09】 两点与两个水平极限
fig = figure;
ax = axes(fig);
x = (-1200:1200)/100;
y = 3+2*x./(2+abs(x));
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
k = abs(x)==2;
p = plot(ax,l.XData(k),l.YData(k),'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style206(ax,'用同一个式子穿过两点','x','y', ...
    [-12.9 12.9],[-0.8 5.9],-12:2:12,0:5)
fprintf('%g %g\n',[p.XData;p.YData])

%% 【10】 断口两边不连线
fig = figure;
ax = axes(fig);
x = [(-800:199)/100 NaN (201:800)/100];
y = 2-2./(x-2);
l = plot(ax,x,y,LineWidth=3.5);
style206(ax,'同一高度的上方和下方','x','y', ...
    [-8.8 8.8],[-6.8 6.8],-8:2:8,-6:2:6)
j = find(isnan(x));
k = [find(x==0) j-1 j+1];
fprintf('%.2f %.0f\n',[l.XData(k);l.YData(k)])

%% 【11】 两种断口分别验方向
fig = figure;
ax = axes(fig);
x = (-900:900)/100;
x(x==-3 | x==2) = NaN;
b = 2*ones(size(x));
b(x>2) = 4;
y = b+1./(x+3).^2+1./(x-2);
l = plot(ax,x,y,LineWidth=3.5);
style206(ax,'平方倒数与一次倒数','x','y', ...
    [-9.8 9.8],[-5.8 8.9],[-8 -6 -3 0 2 4 6 8],-4:2:8)
k = ismember(x,[-3.1 -2.9 1.9 2.1]);
fprintf('%.1f %g %.3f\n',[x(k);b(k);l.YData(k)])

%% 【12】 比较曲线与斜线的高度
fig = figure;
ax = axes(fig);
x = (-900:1100)/100;
x(x==1) = NaN;
y = x+5./(x-1);
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
plot(ax,[-9 11],[-9 11],'--',LineWidth=2)
style206(ax,'靠近斜线时的高度差','x','y', ...
    [-10 12],[-12 14],-8:4:8,-9:3:12)
k = ismember(x,[-9 0 2 11]);
v = l.YData(k);
fprintf('%g %g %g\n',[x(k);v;v-x(k)])

%% 【13】 用对称点核对奇性
fig = figure;
ax = axes(fig);
x = (-900:900)/100;
x(abs(x)==3) = NaN;
y = -x+5*x./(9-x.^2);
l = plot(ax,x,y,LineWidth=3.5);
style206(ax,'把右侧的点绕原点转半圈','x','y', ...
    [-9.8 9.8],[-12 12],-9:3:9,-10:5:10)
k = ismember(abs(x),[2.9 3.1 9]);
fprintf('%.1f %.3f\n',[x(k);l.YData(k)])

%% 【14】 曲线之外的两次赋值
fig = figure;
ax = axes(fig);
x = (-600:900)/100;
x(x==2) = NaN;
y = 2-2./(x-2);
y(x>2) = y(x>2)+2;
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
o = plot(ax,4,y(x==4),'o',Color=l.Color,LineWidth=3, ...
    MarkerFaceColor='w',MarkerSize=16);
p = plot(ax,[2 4],[1 5],'o',Color=l.Color, ...
    MarkerFaceColor=l.Color,MarkerSize=13);
style206(ax,'同一横坐标上怎样标记','x','y', ...
    [-6.8 9.8],[-5.7 7.8],-6:2:8,-5:1:7)
fprintf('%g %g\n',[o.XData p.XData;o.YData p.YData])

%% 【15】 先看头十个单位
fig = figure;
ax = axes(fig);
x = (0:1000)/100;
y = x.^2./(3.^x);
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
k = ismember(x,0:3);
p = plot(ax,x(k),y(k),'o',Color=l.Color,MarkerFaceColor=l.Color, ...
    MarkerSize=13);
style206(ax,'分子和分母都在增大','x','y', ...
    [-0.9 10.6],[-0.07 0.56],0:10,0:0.1:0.5)
fprintf('%g %.5f\n',[p.XData;p.YData])

%% 【16】 放大幂的百分位
fig = figure;
ax = axes(fig);
u = (100:1600)/100;
x = 1000*u;
y = (1+2./x).^x;
v = 100*(y-7.38);
l = plot(ax,u,v,LineWidth=3.5);
style206(ax,'观察百分位上的变化','u','v', ...
    [-1.5 17.2],[-0.85 1.25],0:4:16,-0.5:0.5:1)
k = ismember(u,[1 4 8 16]);
fprintf('%.0f %.5f %.4f\n',[x(k);y(k);l.YData(k)])

%% 【17】 对数分母在半点换号
fig = figure;
ax = axes(fig);
x = (1:1000)/200;
k = x~=0.5;
y = NaN(size(x));
y(k) = (x(k)-1)./log(2*x(k));
l = plot(ax,x,y,LineWidth=3.5);
style206(ax,'对数分母在 0.5 处换号','x','y', ...
    [-0.6 5.3],[-3.6 3.6],0:0.5:5,-3:3)
m = x==0.4 | x==0.6 | x==1 | x==5;
fprintf('%g %.5f\n',[x(m);l.YData(m)])

%% 【18】 两个分母分开判断
fig = figure;
ax = axes(fig);
x = (1:9000)/1000;
k = x~=1;
y = NaN(size(x));
y(k) = 3./(1+x(k))-2./log(x(k));
l = plot(ax,x,y,LineWidth=3.5);
style206(ax,'有限左端与向右延伸的曲线','x','y', ...
    [-0.8 9.5],[-9 10],0:9,-8:2:8)
m = [1 10 800 1200 4000 9000];
fprintf('%g %.5f\n',[x(m);l.YData(m)])

%% 【19】 相加后的剩余高度
fig = figure;
ax = axes(fig);
x = (-2000:0)/100;
y = sqrt(4*x.^2+12*x+13)+2*x;
l = plot(ax,x,y,LineWidth=3.5);
style206(ax,'向左追踪两项相加的结果','x','y', ...
    [-21 2],[-4.2 4.6],-20:4:0,-4:2:4)
m = x==-20 | x==-10 | x==-5 | x==0;
fprintf('%g %.5f\n',[x(m);l.YData(m)])

%% 【20】 两条根式的差逐渐变平
fig = figure;
ax = axes(fig);
x = (0:4000)/100;
a = 2*x+3;
b = 2*x-1;
y = sqrt(a.^2+1)-sqrt(b.^2+4);
l = plot(ax,x,y,LineWidth=3.5);
style206(ax,'两个根式相减后的高度','x','y', ...
    [-3 42],[-0.7 4.9],0:5:40,0:4)
m = x==0 | x==5 | x==20 | x==40;
fprintf('%g %.5f\n',[x(m);l.YData(m)])

%% 【21】 一次分式的两条渐近线
fig = figure;
ax = axes(fig);
x = (-1100:1000)/100;
k = x~=-2;
y = NaN(size(x));
u = x(k);
y(k) = (3*u-2)./(u+2);
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
xline(ax,-2,'--',Color=[0.78 0.28 0.1],LineWidth=2);
yline(ax,3,'--',Color=[0.78 0.28 0.1],LineWidth=2);
style206(ax,'一次分式的两条渐近线','x','y', ...
    [-12 11],[-7 12],-10:2:10,-6:3:9)
m = x==-10 | x==-3 | x==-1 | x==6;
fprintf('%g %.5f\n',[x(m);l.YData(m)])

%% 【22】 两个极点把曲线分成三支
fig = figure;
ax = axes(fig);
x = (-800:800)/100;
k = abs(x)~=2;
y = NaN(size(x));
u = x(k);
y(k) = (2*u.^2+4)./(u.^2-4);
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
xline(ax,-2,'--',Color=[0.78 0.28 0.1],LineWidth=2);
xline(ax,2,'--',Color=[0.78 0.28 0.1],LineWidth=2);
yline(ax,2,'--',Color=[0.78 0.28 0.1],LineWidth=2);
style206(ax,'两个极点把曲线分成三支','x','y', ...
    [-8.5 8.5],[-8 9],-8:2:8,-6:2:8)
m = abs(x)==4 | abs(x)==1 | x==0;
fprintf('%g %.5f\n',[x(m);l.YData(m)])

%% 【23】 两处断笔只有一个极点
fig = figure;
ax = axes(fig);
x = (-1000:1200)/100;
k = abs(x)~=2;
y = NaN(size(x));
u = x(k);
y(k) = (3*u.^2+8*u+4)./(u.^2-4);
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
xline(ax,2,'--',Color=[0.78 0.28 0.1],LineWidth=2);
yline(ax,3,'--',Color=[0.78 0.28 0.1],LineWidth=2);
o = plot(ax,-2,1,'o',Color=l.Color,LineWidth=3, ...
    MarkerFaceColor='w',MarkerSize=16);
style206(ax,'两处断笔只有一个极点','x','y', ...
    [-11 13],[-7 12],-10:2:12,-6:3:9)
m = abs(x)==1 | abs(x)==2 | abs(x)==3;
fprintf('%g %.5f\n',[x(m);l.YData(m)])

%% 【24】 四次分母的两个实零点
fig = figure;
ax = axes(fig);
x = (-300:300)/100;
k = abs(x)~=1;
y = NaN(size(x));
u = x(k);
y(k) = (2*u.^4+7)./(1-u.^4);
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
xline(ax,-1,'--',Color=[0.78 0.28 0.1],LineWidth=2);
xline(ax,1,'--',Color=[0.78 0.28 0.1],LineWidth=2);
yline(ax,-2,'--',Color=[0.78 0.28 0.1],LineWidth=2);
style206(ax,'四次分母的两个实零点','x','y', ...
    [-3.25 3.25],[-12 16],-3:1:3,[-10 -5 -2 0 5 10 15])
m = x==0 | abs(x)==2;
fprintf('%g %.5f\n',[x(m);l.YData(m)])

%% 【25】 两端的高度都没有停下
fig = figure;
ax = axes(fig);
x = (-1000:1000)/100;
k = abs(x)~=2;
y = NaN(size(x));
u = x(k);
y(k) = (u.^3+4)./(u.^2-4);
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
xline(ax,-2,'--',Color=[0.78 0.28 0.1],LineWidth=2);
xline(ax,2,'--',Color=[0.78 0.28 0.1],LineWidth=2);
style206(ax,'两端的高度都没有停下','x','y', ...
    [-11 11],[-14 13],-10:2:10,-12:4:12)
m = abs(x)==10 | abs(x)==3 | x==0;
fprintf('%g %.5f\n',[x(m);l.YData(m)])

%% 【26】 横轴也是一条水平渐近线
fig = figure;
ax = axes(fig);
x = (-600:1000)/100;
k = x~=2;
y = NaN(size(x));
u = x(k);
y(k) = 3*exp(u)./(exp(u)-exp(2));
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
xline(ax,2,'--',Color=[0.78 0.28 0.1],LineWidth=2);
yline(ax,3,'--',Color=[0.78 0.28 0.1],LineWidth=2);
style206(ax,'横轴也是一条水平渐近线','x','y', ...
    [-7 11],[-6 9],-6:2:10,-4:2:8)
m = x==-6 | x==1 | x==3 | x==10;
fprintf('%g %.5f\n',[x(m);l.YData(m)])

%% 【27】 先看中心附近
fig = figure;
ax = axes(fig);
x = (-1000:1000)/100;
y = (5*x.^2+20000)./(x.^2+10000);
l = plot(ax,x,y,LineWidth=3.5);
style206(ax,'只看中心附近的二十个单位','x','y', ...
    [-11 11],[-0.8 5.8],-10:2:10,0:5)
m = abs(x)==10 | x==0;
fprintf('%g %.5f\n',[x(m);l.YData(m)])

%% 【28】 再看更远的范围
fig = figure;
ax = axes(fig);
x = -1000:1000;
y = (5*x.^2+20000)./(x.^2+10000);
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
yline(ax,5,'--',Color=[0.78 0.28 0.1],LineWidth=2);
style206(ax,'横坐标的范围扩大一百倍','x','y', ...
    [-1100 1100],[-0.8 5.8],-1000:250:1000,0:5)
m = abs(x)==1000 | abs(x)==100 | x==0;
fprintf('%g %.5f\n',[x(m);l.YData(m)])

%% 【29】 根式商在两端的符号
fig = figure;
ax = axes(fig);
x = (-2400:2400)/100;
k = x~=2;
y = NaN(size(x));
u = x(k);
y(k) = sqrt(4*u.^2+9)./(u-2);
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
xline(ax,2,'--',Color=[0.78 0.28 0.1],LineWidth=2);
yline(ax,-2,'--',Color=[0.78 0.28 0.1],LineWidth=2);
yline(ax,2,'--',Color=[0.78 0.28 0.1],LineWidth=2);
style206(ax,'根式商在两端的符号','x','y', ...
    [-26 26],[-9 10],[-20 -10 0 2 10 20],-8:2:8)
m = abs(x)==10 | abs(x)==20 | x==0;
fprintf('%g %.5f\n',[x(m);l.YData(m)])

%% 【30】 整数幂的五种走向
fig = figure;
ax = axes(fig);
x = (-300:300)/100;
u = x;
u(x==0) = NaN;
p = plot(ax,x,ones(size(x)),x,x,x,x.^2, ...
    x,1./u,'--',x,1./u.^2,'--',LineWidth=3);
style206(ax,'整数幂的五种走向','x','y', ...
    [-3.2 3.2],[-4.6 6.4],-3:3,-4:2:6)
ax.YLabel.Position = [-0.22 6.75 0];
legend(ax,p,{'1','x','x^2','1/x','1/x^2'}, ...
    Location='southwest',NumColumns=3,FontSize=17)
k = [101 501];
fprintf('%g %g %g\n',[x(k);p(4).YData(k);p(5).YData(k)])

%% 【31】 三个交点都穿过横轴
fig = figure;
ax = axes(fig);
x = (-300:300)/100;
y = x.^3-4*x;
p = plot(ax,x,y,LineWidth=3.5);
style206(ax,'三个交点都穿过横轴','x','y', ...
    [-2.7 2.7],[-7.5 7.5],[-1 0 1],-6:3:6)
u = [-2 -1 0 1 2];
k = 301+100*u;
fprintf('%g %.8g\n',[p.XData(k);p.YData(k)])

%% 【32】 原点两侧的高度同号
fig = figure;
ax = axes(fig);
x = (-300:300)/100;
y = x.^2.*(4-x.^2);
p = plot(ax,x,y,LineWidth=3.5);
style206(ax,'原点两侧的高度同号','x','y', ...
    [-2.65 2.65],[-6.8 5.6],[-1 0 1],-6:2:4)
u = [-2 -1 0 1 2];
k = 301+100*u;
fprintf('%g %.8g\n',[p.XData(k);p.YData(k)])

%% 【33】 平方因子把一次穿越变成接触
fig = figure;
ax = axes(fig);
x = (-300:300)/100;
y = (x+1).^2.*(x-2);
p = plot(ax,x,y,LineWidth=3.5);
style206(ax,'平方因子把一次穿越变成接触','x','y', ...
    [-2.65 2.8],[-8.8 7.6],[-2 0 1],-8:2:6)
u = [-2 -1 0 2];
k = 301+100*u;
fprintf('%g %.8g\n',[p.XData(k);p.YData(k)])

%% 【34】 三重根两侧仍然变号
fig = figure;
ax = axes(fig);
x = (-300:300)/100;
y = -(x+2).*(x-1).^3;
p = plot(ax,x,y,LineWidth=3.5);
style206(ax,'三重根两侧仍然变号','x','y', ...
    [-2.6 2.8],[-8.5 9.8],[-1 0 2],-8:4:8)
u = [-2 0 1 2];
k = 301+100*u;
fprintf('%g %.8g\n',[p.XData(k);p.YData(k)])

%% 【35】 只连五个零点会漏掉四段起伏
fig = figure;
ax = axes(fig);
x = (-300:300)/100;
y = x.^2.*(x.^2-1).*(x.^2-4);
p = plot(ax,x,y,LineWidth=3.5);
style206(ax,'只连五个零点会漏掉四段起伏','x','y', ...
    [-2.38 2.38],[-7.8 4.8],-2:0.5:2,-6:2:4)
u = [-1.5 -0.5 0.5 1.5];
k = 301+100*u;
fprintf('%g %.8g\n',[p.XData(k);p.YData(k)])

%% 【36】 偏差缩小仍能反复穿过水平线
fig = figure;
ax = axes(fig);
x = (-400:400)/100;
y = 2+cos(pi*x)./(1+x.^2);
p = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
plot(ax,[-4 4],[2 2],'--',LineWidth=2.5)
style206(ax,'偏差缩小仍能反复穿过水平线','x','y', ...
    [-4.4 4.4],[-0.6 3.6],-4:4,[0 1 2 3])
k = 401:100:801;
fprintf('%g %.7g\n',[p.XData(k);p.YData(k)-2])

%% 【37】 近看两条曲线
fig = figure;
ax = axes(fig);
x = (-200:200)/100;
a = x.^3-3*x;
b = x.^3;
p = plot(ax,x,a,x,b,'--',LineWidth=3.5);
style206(ax,'近看两条曲线','x','y', ...
    [-2.35 2.35],[-9.6 9.6],-2:2,-8:4:8)
k = 1:100:401;
fprintf('%g %g %g\n',[p(1).XData(k);p(1).YData(k);p(2).YData(k)])

%% 【38】 放大横纵范围后再比较
fig = figure;
ax = axes(fig);
x = (-200:200)/20;
a = x.^3-3*x;
b = x.^3;
p = plot(ax,x,a,x,b,'--',LineWidth=3.5);
style206(ax,'放大横纵范围后再比较','x','y', ...
    [-11 11],[-1180 1180],-10:5:10,-1000:500:1000)
k = 1:100:401;
fprintf('%g %g %g\n',[p(1).XData(k);p(1).YData(k);p(2).YData(k)])

%% 【39】 曲线过门限和记录达标
fig = figure;
ax = axes(fig);
t = (0:800)/50;
s = [9 10];
v = 3*(1-exp(-t/4));
a = 3*(1-exp(-s/4));
plot(ax,t,1000*(v-2.7),LineWidth=3.5)
hold(ax,'on')
p = plot(ax,s,1000*(a-2.7),'ko',MarkerFaceColor='k',MarkerSize=10);
style206(ax,'曲线过门限和记录达标','t / ms','差 / mV', ...
    [-1.6 17],[-150 150],0:2:16,-100:50:100)
fprintf('%g %.7f %.2f %d\n',[p.XData;a;p.YData;a>=2.7])

%% 【40】 虚线上的值能否计入
fig = figure;
ax = axes(fig);
t = (0:800)/100;
p = plot(ax,t,exp(-t/2),LineWidth=3.5);
hold(ax,'on')
plot(ax,[0 8],[0.25 0.25],'--',LineWidth=2.5)
style206(ax,'余量严格小于四分之一','t / s','r', ...
    [-0.8 8.6],[-0.2 1.2],0:8,0:0.25:1)
k = [201 301];
v = p.YData(k);
fprintf('%g %.7f %d\n',[p.XData(k);v;v<0.25])

%% 【41】 误差何时保持在虚线下方
fig = figure;
ax = axes(fig);
x = (0:800)/100;
y = (3*x.^2-1)./(x.^2+1);
p = plot(ax,x,abs(y-3),LineWidth=3.5);
hold(ax,'on')
plot(ax,[0 8],[0.25 0.25],'--',LineWidth=2.5)
style206(ax,'误差何时保持在虚线下方','x','误差', ...
    [-0.8 8.6],[-0.28 1.15],0:8,0:0.25:1)
k = [301 401];
fprintf('%g %.7f\n',[p.XData(k);p.YData(k)])
