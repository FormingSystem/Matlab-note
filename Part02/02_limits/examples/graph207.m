%% 【01】 固定切点与移动的交点
fig = figure;
ax = axes(fig);
x = (-80:340)/100;
p = plot(ax,x,x.^2+1,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,x,5*(x-2)+5,LineWidth=3);
r = plot(ax,x,4*(x-2)+5,'--',LineWidth=3.5,Color='#78249C');
plot(ax,[2 3],[5 10],'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'割线与切线经过同一个定点','x','y', ...
    [-1 3.9],[-4 14],-0.5:0.5:3.5,-2:2:12)
legend(ax,[p q r],{'曲线','割线','切线'},Location='northwest',FontSize=18)
k = [281 381];
fprintf('%g %g %g %g\n',[x(k);p.YData(k);q.YData(k);r.YData(k)])

%% 【02】 在切点周围放大
fig = figure;
ax = axes(fig);
z = (-100:100)/100;
f = @(x) x.^2+1;
r = 2;
p = plot(ax,z,(f(2+r*z)-5)/r,LineWidth=3.5);
hold(ax,'on')
r = 0.2;
q = plot(ax,z,(f(2+r*z)-5)/r,LineWidth=4);
s = plot(ax,z,4*z,'--',LineWidth=3,Color='#652089');
style206(ax,'缩小观察半径，比较曲线和切线','z','w', ...
    [-1.35 1.35],[-5.5 7],-1:0.25:1,-4:2:6)
legend(ax,[p q s],{'半径 2','半径 0.2','切线'}, ...
    Location='northwest',FontSize=18)
k = [1 101 201];
fprintf('%g %.1f %.1f %.1f\n',[z(k);p.YData(k);q.YData(k);s.YData(k)])

%% 【03】 在双曲线上画切线
fig = figure;
ax = axes(fig);
x = (50:800)/100;
p = plot(ax,x,6./x,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,x,2-(2/3)*(x-3),'--',LineWidth=3.5);
plot(ax,3,2,'ko',MarkerSize=11,MarkerFaceColor='k')
style206(ax,'双曲线正支与切线','x','y', ...
    [-0.8 9],[-2.5 8.5],0:8,-2:2:8)
legend(ax,[p q],{'双曲线','切线'},Location='northeast',FontSize=18)
k = [151 251 351];
fprintf('%g %.5f %.5f\n',[x(k);p.YData(k);q.YData(k)])

%% 【04】 同一次下落的两个方向
fig = figure;
ax = axes(fig);
b = sqrt(60/4.9);
t = linspace(0,b,301);
s = 4.9*t.^2;
p = plot(ax,t,s,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,t,60-s,LineWidth=3.5);
plot(ax,[2 2],[19.6 40.4],'ko',MarkerSize=10,MarkerFaceColor='k')
style206(ax,'下落距离增加，离地高度减少','t / s','长度 / m', ...
    [-0.4 4.4],[-8 76],0:0.5:4,0:10:70)
legend(ax,[p q],{'下落距离','离地高度'},Location='north',FontSize=17)
k = [1 151 301];
fprintf('%.4f %.1f %.1f\n',[t(k);p.YData(k);q.YData(k)])

%% 【05】 过同一点的两个方向
fig = figure;
ax = axes(fig);
x = (-50:620)/100;
p = plot(ax,x,x.^2-6*x+5,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,x,2*x-11,'--',LineWidth=3.5);
r = plot(ax,x,-2*x+5,':',Color='#742798',LineWidth=4);
plot(ax,4,-3,'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'经过同一点，斜率是否正确','x','y', ...
    [-1 7],[-7 8],0:6,-6:2:6)
legend(ax,[p q r],{'曲线','斜率 2','斜率 −2'},Location='north',FontSize=17)
k = [351 451 551];
fprintf('%g %g %g %g\n',[x(k);p.YData(k);q.YData(k);r.YData(k)])

%% 【06】 穿过两侧读数的直线
fig = figure;
ax = axes(fig);
t = [1 2 3 4 5];
u = [310 222 160 114 78];
p = plot(ax,t,u,'o',MarkerSize=12,MarkerFaceColor='#0072BD');
hold(ax,'on')
q = plot(ax,t(2:2:4),u(2:2:4),'--',LineWidth=3);
style206(ax,'按两侧等距记录估计斜率','t / s','U / mV', ...
    [-0.6 6],[-35 370],0:5,0:50:350)
legend(ax,[p q],{'采样点','跨点割线'},Location='northeast',FontSize=18)
fprintf('%g %g\n',[q.XData;q.YData])
fprintf('%g %g\n',[p.YData(3);mean(q.YData)])

%% 【07】 以相同倍数放大两轴
fig = figure;
ax = axes(fig);
u = (-200:200)/200;
r = [1 0.4 0.05];
v = expm1(u(:)*r)./r;
p = plot(ax,u,v,LineWidth=3.1);
hold(ax,'on')
q = plot(ax,u,u,'k--',LineWidth=2);
style206(ax,'指数曲线的三个观察范围','u','v', ...
    [-1.16 1.16],[-1.25 2],-1:0.5:1,-1:0.5:1.5)
legend(ax,[p(:);q],{'r = 1','r = 0.4','r = 0.05','v = u'}, ...
    Location='northwest',FontSize=17)
b = [p(1).YData(end) p(2).YData(end) p(3).YData(end)];
fprintf('%g %.5f\n',[r;b])

%% 【08】 放大抛物线与切线
fig = figure;
ax = axes(fig);
u = (-100:100)/100;
b = -2*u;
p = plot(ax,u,b+u.^2,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,u,b+u.^2/8,LineWidth=3.5);
l = plot(ax,u,b,'k--',LineWidth=2);
style206(ax,'比较抛物线与切线的间隔','u','v', ...
    [-1.2 1.2],[-2.6 3.5],-1:0.5:1,-2:3)
legend(ax,[p q l],{'r = 1','r = 1/8','切线'}, ...
    Location='northeast',FontSize=17)
k = [1 101 201];
fprintf('%g %g %g %g\n',[u(k);p.YData(k);q.YData(k);l.YData(k)])

%% 【09】 穿过切点的曲线
fig = figure;
ax = axes(fig);
u = (-100:100)/100;
p = plot(ax,u,u+u.^3,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,u,u+u.^3/16,LineWidth=3.5);
l = plot(ax,u,u,'k--',LineWidth=2);
style206(ax,'曲线在切点两侧的相对位置','u','v', ...
    [-1.2 1.2],[-2.4 2.4],-1:0.5:1,-2:2)
legend(ax,[p q l],{'r = 1','r = 1/4','切线'}, ...
    Location='northwest',FontSize=17)
k = [1 101 201];
fprintf('%g %g %g\n',[u(k);p.YData(k)-l.YData(k);q.YData(k)-l.YData(k)])

%% 【10】 等高两点的两条切线
fig = figure;
ax = axes(fig);
x = (-80:200)/100;
y = 2+x.^2-x.^3;
p = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
b = plot(ax,x,2*ones(size(x)),'--',LineWidth=2.8);
c = plot(ax,x,3-x,'-.',Color='#257249',LineWidth=2.8);
k = x==0 | x==1;
plot(ax,x(k),y(k),'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'同一高度上的两个切点','x','y', ...
    [-1 2.25],[-2.4 4.3],-0.5:0.5:2,-2:4)
fprintf('%g %g %g %g\n',[x(k);p.YData(k);b.YData(k);c.YData(k)])

%% 【11】 根式曲线上的两条切线
fig = figure;
ax = axes(fig);
x = (-25:400)/100;
p = plot(ax,x,sqrt(4*x+1),LineWidth=3.5);
hold(ax,'on')
b = plot(ax,x,1+2*x,'--',LineWidth=2.8);
c = plot(ax,x,3+2*(x-2)/3,'-.',Color='#257249',LineWidth=2.8);
k = x==0 | x==2;
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'根式曲线上的两条切线','x','y', ...
    [-0.6 4.4],[-1 6],0:4,0:5)
s = diff(b.YData(x==0 | x==1));
w = diff(c.YData(x==2 | x==3));
fprintf('%g %g %.6f\n',[x(k);p.YData(k);s w])

%% 【12】 四条割线和一条切线
fig = figure;
ax = axes(fig);
t = (0:600)/100;
s = @(z) (z-2).^2/2+1;
p = plot(ax,t,s(t),LineWidth=3.5);
assert(p.YData(401)==3)
hold(ax,'on')
u = [0 2 5 6];
b = [4*ones(1,4);u];
q = plot(ax,b,s(b),LineWidth=2.4,Marker='o',MarkerSize=8);
l = plot(ax,[2 6],[-1 7],'k--',LineWidth=2.8);
style206(ax,'同一时刻附近的平均速度','t / s','s / m', ...
    [-0.6 6.6],[-1.8 10],0:6,0:2:8)
m = arrayfun(@(z) diff(z.YData)/diff(z.XData),q);
fprintf('%g %g\n',[u;m(:).'])
fprintf('%g\n',diff(l.YData)/diff(l.XData))

%% 【13】 沿标尺运动的位置记录
fig = figure;
ax = axes(fig);
t = [0 2 3 5 7 8];
s = [1 5 5 1 1 4];
p = plot(ax,t,s,'-o',LineWidth=3.5,MarkerSize=11, ...
    MarkerFaceColor='#16749E');
style206(ax,'位置随时间的变化','t / s','s / m', ...
    [-0.7 8.7],[-0.8 6],0:8,0:5)
fprintf('%g %g\n',[p.XData;p.YData])

%% 【14】 各段内部的速度
fig = figure;
ax = axes(fig);
t = [0 2 3 5 7 8];
s = [1 5 5 1 1 4];
v = diff(s)./diff(t);
b = [t(1:end-1);t(2:end)];
p = plot(ax,b,[v;v],'-o',LineWidth=3.5,MarkerSize=11, ...
    Color='#136A99',MarkerFaceColor='white');
style206(ax,'只看每段内部的速度','t / s','v / (m/s)', ...
    [-0.7 8.7],[-2.8 3.9],0:8,-2:3)
z = arrayfun(@(q) q.YData(1),p);
fprintf('%g %g %g\n',[b;z(:).'])

%% 【15】 两台车从同一点出发
fig = figure;
ax = axes(fig);
t = (0:800)/100;
p = plot(ax,t,2*t,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,t,t.^2/4,'--',LineWidth=3.5);
style206(ax,'两台车的位置记录','t / s','s / m', ...
    [-0.8 8.7],[-2.6 18],0:8,0:2:16)
legend(ax,[p q],{'甲','乙'},Location='northwest',FontSize=17)
k = ismember(t,[0 2 4 6 8]);
fprintf('%g %g %g\n',[p.XData(k);p.YData(k);q.YData(k)])

%% 【16】 沿曲线比较四条切线
fig = figure;
ax = axes(fig);
x = (-225:225)/100;
f = @(z) z.^3-3*z+4;
a = [-2 -1 0 1.5];
m = 3*a.^2-3;
p = plot(ax,x,f(x),LineWidth=3.5);
assert(p.YData(226)==4)
hold(ax,'on')
h = [-1;1]*[0.25 0.45 0.48 0.45];
q = plot(ax,a+h,f(a)+h.*m,'--',Color='#AE4115',LineWidth=3.2);
plot(ax,a,f(a),'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'沿曲线比较四个方向','x','y', ...
    [-2.55 2.55],[-1.4 9.7],-2:0.5:2,0:2:8)
b = arrayfun(@(z) diff(z.YData)/diff(z.XData),q);
fprintf('%g %.5g\n',[a;b(:).'])

%% 【17】 曲线上的区间和切点
fig = figure;
ax = axes(fig);
x = (0:1000)/100;
y = 4+(x-4).^2/4;
p = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
k = mod(x,1)==0;
plot(ax,x(k),y(k),'o',Color=p.Color,MarkerFaceColor=p.Color,MarkerSize=9)
q = plot(ax,[3 9],[2 8],'--',LineWidth=3);
style206(ax,'从曲线上读区间和方向','x','y', ...
    [-0.9 10.9],[-1.5 14.4],0:10,0:2:14)
b = ismember(x,[0 2 4 6 8 10]);
fprintf('%g %g\n',[p.XData(b);p.YData(b)])
fprintf('%g %g\n',[q.XData;q.YData])

%% 【18】 同一点的同一条切线
fig = figure;
ax = axes(fig);
x = (20:380)/100;
v = 1-3*(x-2);
d = (x-2).^2;
p = plot(ax,x,v+d,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,x,v-d,LineWidth=3.5);
r = plot(ax,x,v,'k--',LineWidth=2.5);
plot(ax,2,1,'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'同一点的同一条切线','x','y', ...
    [-0.4 4.2],[-8.5 10.5],1:4,[-6 -3 1 4 7])
k = ismember(x,[1 2 3]);
fprintf('%g %g %g %g\n',[p.XData(k);p.YData(k);r.YData(k);q.YData(k)])

%% 【19】 同一条直线与三次曲线
fig = figure;
ax = axes(fig);
x = (-100:250)/100;
p = plot(ax,x,1+2*x.^2-x.^3,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,x,x+1,'--',LineWidth=3);
plot(ax,[0 1],[1 2],'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'同一条直线与三次曲线','x','y', ...
    [-1.35 2.9],[-2.8 4.8],-1:0.5:2.5,[-2 -1 1 2 3 4])
k = ismember(x,[-0.5 0 0.5 1 1.5]);
v = p.YData(k)-q.YData(k);
fprintf('%g %g %g %g\n',[p.XData(k);p.YData(k);q.YData(k);v])

%% 【20】 水平切线与等高点
fig = figure;
ax = axes(fig);
x = (-300:500)/100;
p = plot(ax,x,6*x./(1+x.^2),LineWidth=3.5);
hold(ax,'on')
q = plot(ax,x,3*ones(size(x)),'--',LineWidth=3);
k = ismember(x,[0.5 1 2]);
plot(ax,x(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'水平切线与等高点','x','y', ...
    [-3.5 5.6],[-3.8 4],[-3 -2 -1 0.5 1 2 3 4 5],[-3 -2 -1 1 2 3])
v = p.YData(k)-q.YData(k);
fprintf('%g %g %.1f\n',[p.XData(k);p.YData(k);v])

%% 【21】 两条直线各切在哪里
fig = figure;
ax = axes(fig);
x = (-200:200)/100;
p = plot(ax,x,x.^3-3*x+3,LineWidth=3.5);
hold(ax,'on')
q = plot(ax,x,5*ones(size(x)),'--',LineWidth=3);
r = plot(ax,x,3-3*x,'-.',Color='#673794',LineWidth=3);
plot(ax,[-1 0],[5 3],'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'两条直线各切在哪里','x','y', ...
    [-2.4 2.4],[-3.8 9.8],-2:0.5:2,[-3 1 3 5 6 8])
k = x==-1 | x==0;
fprintf('%g %g %g %g\n',[x(k);p.YData(k);q.YData(k);r.YData(k)])

%% 【22】 同一散热片的两段切线
fig = figure;
ax = axes(fig);
t = (0:600)/20;
p = plot(ax,t,20+600./(10+t),LineWidth=3.5);
hold(ax,'on')
u = [0 8];
v = [4 20];
q = plot(ax,u,80-6*u,'--',LineWidth=3);
r = plot(ax,v,50-1.5*(v-10),'-.',Color='#673794',LineWidth=3);
k = t==0 | t==10;
plot(ax,t(k),p.YData(k),'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'同一散热片的两段切线','t/min','T/°C', ...
    [-3 33],[-9 90],5:5:30,10:10:80)
m = [diff(q.YData)/diff(q.XData) diff(r.YData)/diff(r.XData)];
fprintf('%g %g %g\n',[p.XData(k);p.YData(k);m])

%% 【23】 发热元件断电后的温度
fig = figure;
ax = axes(fig);
t = (0:800)/50;
p = plot(ax,t,20+1280./(t+4).^2,LineWidth=3.5);
hold(ax,'on')
u = [2 4 6];
q = plot(ax,u,40-5*(u-4),'r--',LineWidth=3);
plot(ax,[2 6],[50 30],'ro',MarkerSize=12,LineWidth=2.8)
plot(ax,4,40,'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'发热元件断电后的温度','t/min','T/°C', ...
    [-1.5 17.5],[-10 112],2:2:16,10:10:100)
k = ismember(t,u);
fprintf('%g %g %.5f\n',[p.XData(k);q.YData;p.YData(k)])

%% 【24】 同一高度的两条切线
fig = figure;
ax = axes(fig);
x = (-50:250)/100;
f = @(x) 3-2*(x-1).^2;
p = plot(ax,x,f(x),LineWidth=3.5);
hold(ax,'on')
a = [0 1 2];
m = [4 0 -4];
u = [-0.35 0.35];
for k = 1:3
    plot(ax,a(k)+u,f(a(k))+m(k)*u,'--', ...
        Color='#AB3A17',LineWidth=2.5)
end
plot(ax,a,f(a),'ko',MarkerFaceColor='k',MarkerSize=9)
style206(ax,'同一高度的两条切线','x','y', ...
    [-0.7 2.7],[-2 4],-0.5:0.5:2.5,-1:3)
fprintf('%g %g %g\n',[a;p.YData(51+100*a);m])

%% 【25】 接头左右的两格斜率
fig = figure;
ax = axes(fig);
x = (-200:400)/100;
y = 2+2*(x+1);
b = x>=-1 & x<=1;
y(b) = 3-x(b).^2;
b = x>1 & x<=3;
y(b) = 1+(x(b)-2).^2;
b = x>3;
y(b) = 2+2*(x(b)-3);
p = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
k = find(x==-1 | x==1 | x==3);
plot(ax,x(k),y(k),'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'两条抛物线与两段直线','x','y', ...
    [-2.5 4.5],[-0.8 5],-2:4,1:4)
s = diff(p.YData)./diff(p.XData);
fprintf('%g %g %.2f %.2f\n',[x(k);p.YData(k);s(k-1);s(k)])

%% 【26】 只改右侧的一段
fig = figure;
ax = axes(fig);
x = (-399:399)/100;
y = 1+(x+2).^2/2;
b = x>1;
u = x(b);
y(b) = y(b)+(u-1).^2./(4-u);
p = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
xline(ax,4,'--',LineWidth=2.5)
plot(ax,-4,3,'o',MarkerFaceColor='w', ...
    Color=p.Color,MarkerSize=13,LineWidth=3)
style206(ax,'只改右侧的一段','x','y', ...
    [-4.8 5],[-2 22],-4:4,3:3:21)
k = [1 200 400 500 799];
fprintf('%.2f %.5f\n',[p.XData(k);p.YData(k)])

%% 【27】 分开绘制跳跃的两支
fig = figure;
ax = axes(fig);
u = (-299:-101)/100;
x = (-100:299)/100;
y = 2-x;
b = x>1;
y(b) = 2./(3-x(b));
p = plot(ax,u,ones(size(u)),LineWidth=3.5);
hold(ax,'on')
q = plot(ax,x,y,Color=p.Color,LineWidth=3.5);
plot(ax,-1,1,'o',Color=p.Color, ...
    MarkerFaceColor='w',MarkerSize=13,LineWidth=3)
plot(ax,-1,3,'ko',MarkerFaceColor='k',MarkerSize=10)
xline(ax,3,'--',LineWidth=2)
style206(ax,'跳跃和折角','x','y', ...
    [-3.5 3.8],[-0.8 5.5],-3:3,1:5)
k = [1 201];
fprintf('%.2f %g\n',[p.XData(end) q.XData(k);p.YData(end) q.YData(k)])

%% 【28】 温度与输出电压
fig = figure;
ax = axes(fig);
t = 0:10:40;
u = [260 200 160 130 110];
p = plot(ax,t,u,'-o',MarkerSize=10, ...
    MarkerFaceColor='#155B8A',LineWidth=3);
style206(ax,'温度与输出电压','T / ℃','U / mV', ...
    [-5 45],[-30 300],0:10:40,[50 110 130 160 200 260])
fprintf('%g %g\n',[p.XData;p.YData])

%% 【29】 两组频率下的幅值
fig = figure;
ax = axes(fig);
f = (0:240)/10;
a = @(x) 100-(x-12).^2/2;
plot(ax,f,a(f),LineWidth=3.5)
hold(ax,'on')
s = [4 8 16 20];
p = plot(ax,s,a(s),'ko',MarkerFaceColor='k',MarkerSize=10);
style206(ax,'模拟幅频响应','f / kHz','A / mV', ...
    [-3 27],[-12 120],0:2:24,[20 40 68 92 110])
fprintf('%g %g\n',[p.XData;p.YData])

%% 【30】 从虚线上回读两点
fig = figure;
ax = axes(fig);
t = [0 2 4 6 8];
u = [0 24 64 120 192];
x = 0:4;
p = plot(ax,x,24+16*(x-2),'--',LineWidth=3);
hold(ax,'on')
plot(ax,t,u,'ko',MarkerFaceColor='k',MarkerSize=10)
k = [2 4];
plot(ax,p.XData(k),p.YData(k),'o', ...
    Color=p.Color,LineWidth=2,MarkerSize=11)
style206(ax,'模拟产量及局部估计','t / min','L / m', ...
    [-1 9],[-25 220],0:8,[8 24 40 64 120 192])
fprintf('%g %g\n',[p.XData(k);p.YData(k)])

%% 【31】 原点附近的第一幅
fig = figure;
ax = axes(fig);
w = 1;
u = (-1000:1000)/1000;
x = w*u;
y = x-x./(1+(100*x).^2);
p = plot(ax,u,y/w,LineWidth=3.5);
hold(ax,'on')
k = [1001 2001];
a = p.XData(k);
b = p.YData(k);
plot(ax,a,b,'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'横纵坐标都除以 1','X','Y', ...
    [-1.2 1.2],[-1.2 1.2],-1:0.25:1,-1:0.5:1)
fprintf('%g %g %.7f %.7f\n',[w a(2) b(2) diff(b)/diff(a)])

%% 【32】 原点附近的第二幅
fig = figure;
ax = axes(fig);
w = 0.04;
u = (-1000:1000)/1000;
x = w*u;
y = x-x./(1+(100*x).^2);
p = plot(ax,u,y/w,LineWidth=3.5);
hold(ax,'on')
k = [1001 2001];
a = p.XData(k);
b = p.YData(k);
plot(ax,a,b,'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'横纵坐标都除以 0.04','X','Y', ...
    [-1.2 1.2],[-1.2 1.2],-1:0.25:1,-1:0.5:1)
fprintf('%g %g %.7f %.7f\n',[w a(2) b(2) diff(b)/diff(a)])

%% 【33】 原点附近的第三幅
fig = figure;
ax = axes(fig);
w = 0.004;
u = (-1000:1000)/1000;
x = w*u;
y = x-x./(1+(100*x).^2);
p = plot(ax,u,y/w,LineWidth=3.5);
hold(ax,'on')
k = [1001 2001];
a = p.XData(k);
b = p.YData(k);
plot(ax,a,b,'ko',MarkerFaceColor='k',MarkerSize=10)
style206(ax,'横纵坐标都除以 0.004','X','Y', ...
    [-1.2 1.2],[-1.2 1.2],-1:0.25:1,-1:0.5:1)
fprintf('%g %g %.7f %.7f\n',[w a(2) b(2) diff(b)/diff(a)])

%% 【34】 左右两段和跨段的割线
fig = figure;
ax = axes(fig);
x = (0:160)/100;
p = plot(ax,x,x.^3,LineWidth=3.5);
hold(ax,'on')
k = [51 101 151];
a = p.XData(k);
b = p.YData(k);
l = [1 2 1];
r = [2 3 3];
c = plot(ax,a(1:2),b(1:2),'--',LineWidth=3);
e = plot(ax,a(2:3),b(2:3),'-.',LineWidth=3);
g = plot(ax,a([1 3]),b([1 3]),':',LineWidth=4);
plot(ax,a,b,'ko',MarkerFaceColor='k',MarkerSize=9)
style206(ax,'三次曲线与三条割线段','x','y', ...
    [-0.2 1.8],[-0.5 4.5],0:0.25:1.5,1:4)
legend(ax,[p c e g],{'曲线','左段','右段','跨段'}, ...
    Location='northwest',FontSize=19)
s = (b(r)-b(l))./(a(r)-a(l));
fprintf('%g %g %g\n',[a(l);a(r);s])
