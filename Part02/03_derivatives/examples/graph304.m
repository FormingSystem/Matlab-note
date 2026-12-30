%% 【01】 用两个斜率画同一位置的直线
fig = figure;
ax = axes(fig);
t = linspace(0,2*pi/3,801);
a = pi/6;
w = [-0.31 0 0.31];
plot(ax,t,6*cos(3*t),'-',a+w,-18*w,'--',a+w,-6*w,'-.','LineWidth',4)
hold(ax,'on')
plot(ax,a,0,'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'角频率 3 rad/s 时，哪条直线沿着位移曲线走','t (s)','s (mm)', ...
    [-0.23 2.26],[-7.8 9.6],0:0.25:2,-6:2:8)
legend(ax,{'位移（向下为正）','斜率 −18 mm/s','斜率 −6 mm/s'}, ...
    'Location','north','Orientation','horizontal','FontSize',18)
fprintf('at %.5f s: slopes %.1f and %.1f\n',a,-18,-6)

%% 【02】 两种平方的斜率
fig = figure;
ax = axes(fig);
x = linspace(-1.55,1.55,801);
da = 2*x.*cos(x.^2);
db = sin(2*x);
p = sqrt(pi/2);
plot(ax,x,da,'-',x,db,'--','LineWidth',4)
hold(ax,'on')
plot(ax,p,0,'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'先平方还是先求正弦，导数曲线也不同','x','斜率', ...
    [-1.8 1.8],[-2.7 3.4],-1.5:0.5:1.5,-2:2)
legend(ax,{'先平方再求正弦','先求正弦再平方'}, ...
    'Location','northwest','Orientation','horizontal','FontSize',19)
fprintf('x = %.5f   dA = %.5f   dB = %.5f\n',p,2*p*cos(p^2),sin(2*p))

%% 【03】 乘积的高度与斜率
fig = figure;
ax = axes(fig);
x = linspace(-1.1,1.1,881);
u = 2*x+1;
v = 1-x.^2;
y = u.^2.*v.^2;
d = 4*u.*v.*(1-x-3*x.^2);
a = (-1+sqrt(13))/6;
b = ((2*a+1)*(1-a^2))^2;
plot(ax,x,y,'-',x,d,'--','LineWidth',4)
hold(ax,'on')
plot(ax,[a a],[0 b],'k:o','LineWidth',2.5,'MarkerFaceColor','k')
style301(ax,'乘积取得局部极大值时，导数在何处过零','x','数值', ...
    [-1.27 1.3],[-8 12],-1:0.25:1,-6:2:10)
legend(ax,{'函数值','导数值','同一个横坐标'}, ...
    'Location','northwest','Orientation','horizontal','FontSize',19)
fprintf('positive peak: x = %.5f   y = %.5f\n',a,b)

%% 【04】 一个时间区间和一个时刻
fig = figure;
ax = axes(fig);
t = linspace(0,10,601);
v = 5*(0.5).^(t/4);
k = 2.5*log(0.5)/4;
w = [-3 0 4];
plot(ax,t,v,'-', [0 4],[5 2.5],'--',4+w,2.5+k*w,'-.','LineWidth',4)
hold(ax,'on')
plot(ax,[0 4],[5 2.5],'ko','MarkerFaceColor','k','MarkerSize',9)
style301(ax,'每四秒减半的电压模型','t (s)','V (V)', ...
    [-1 11],[-0.6 6.9],0:10,0:6)
legend(ax,{'模拟电压','前四秒的割线','第 4 秒末的切线'}, ...
    'Location','north','Orientation','horizontal','FontSize',18)
fprintf('average %.5f   instantaneous %.5f V/s\n',(2.5-5)/4,k)

%% 【05】 尖角和水平切线
fig = figure;
ax = axes(fig);
x = linspace(-1.2,1.2,801);
a = sqrt(x.^2);
b = sqrt(x.^4);
plot(ax,x,a,'-',x,b,'--','LineWidth',4)
hold(ax,'on')
plot(ax,0,0,'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'同在原点取零，一条曲线有尖角，另一条有水平切线','x','y', ...
    [-1.4 1.4],[-0.22 1.9],-1:0.25:1,0:0.25:1.5)
legend(ax,{'平方后开方','四次幂后开方'}, ...
    'Location','northwest','Orientation','horizontal','FontSize',19)
fprintf('at x = -0.6: %.2f   %.2f\n',a(201),b(201))
