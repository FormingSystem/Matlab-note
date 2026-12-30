%% 【01】 同一条轨迹的割线与切线
t = 0:0.01:4;
f = @(u) 2*u.^2-u;
x = [1 3];
u = 2:0.1:4;
ax = axes(figure);
plot(ax,t,f(t),x,f(x),'o--',u,15+11*(u-3),':','LineWidth',3)
style301(ax,'在第 3 秒末读斜率','t','s', ...
    [-0.35 4.5],[-3 31],0:4,0:5:30)
legend(ax,{'位置','1 到 3 秒的割线段','切线'}, ...
    'Location','north','FontSize',20)
fprintf('secant = %g   tangent = %g\n',diff(f(x))/diff(x),4*3-1)

%% 【02】 位置图上的折返点
t = 0:0.01:6;
s = @(t) t.^3-9*t.^2+24*t;
x = [2 4];
ax = axes(figure);
plot(ax,t,s(t),x,s(x),'o','LineWidth',3,'MarkerSize',12)
style301(ax,'位置先增大，再减小，最后又增大','t','s', ...
    [-0.5 6.6],[-4 40],0:6,0:4:36)
fprintf('turns at s = %g and %g m\n',s(x))

%% 【03】 速度图上的零点和斜率
t = 0:0.01:6;
v = @(t) 3*(t-2).*(t-4);
ax = axes(figure);
x = [2 3 4];
plot(ax,t,v(t),x,v(x),'o','LineWidth',3,'MarkerSize',12)
style301(ax,'速度在第 2 秒和第 4 秒末变号','t','v', ...
    [-0.5 6.6],[-6 27],0:6,-3:3:24)
fprintf('v = %g %g %g m/s\n',v(x))

%% 【04】 加速度穿过零的位置
t = 0:0.01:6;
a = 6*(t-3);
ax = axes(figure);
plot(ax,t,a,3,0,'o','LineWidth',3,'MarkerSize',12)
style301(ax,'加速度为零的时刻，速度仍为负','t','a', ...
    [-0.5 6.6],[-21 21],0:6,-18:6:18)
fprintf('a(3) = %g m/s^2\n',a(t==3))

%% 【05】 计数点与平滑模型
t = 0:4;
n = [20 29 47 66 103];
x = 0:0.01:4;
ax = axes(figure);
plot(ax,x,20*1.5.^x,t,n,'o','LineWidth',3,'MarkerSize',13)
style301(ax,'记录只给出五个时刻的个数','t','N', ...
    [-0.4 4.5],[-10 120],0:4,0:20:100)
legend(ax,{'连续模型','计数记录'}, ...
    'Location','north','FontSize',21)
fprintf('at 3 h   count = %d   model = %.1f\n',n(4),20*1.5^3)

%% 【06】 管内流速和局部切线
r = 0:0.01:2;
v = 8-2*r.^2;
u = [0.5 1.8];
ax = axes(figure);
plot(ax,r,v,u,6-4*(u-1),'--',1,6,'o','LineWidth',3,'MarkerSize',12)
style301(ax,'从中心向管壁移动，流速沿半径减小','r','v', ...
    [-0.2 2.25],[-1 10],0:0.5:2,0:2:8)
legend(ax,{'流速','局部切线','切点'}, ...
    'Location','northeast','FontSize',21)
fprintf('v at 1 mm = %g cm/s\n',v(r==1))

%% 【07】 用边际成本预测增量
k = 0:30;
C = @(n) 80+3*n+0.02*n.^2;
inc = C(50+k)-C(50);
est = 5*k;
ax = axes(figure);
plot(ax,k,inc,'o',k,est,'--','LineWidth',2.5,'MarkerSize',8)
style301(ax,'从 50 件起增加产量','k','ΔC', ...
    [-3 34],[-15 190],0:5:30,0:30:180)
legend(ax,{'成本增量','按边际成本估计'}, ...
    'Location','north','FontSize',21)
fprintf('gap at 30 = %.2f\n',inc(end)-est(end))

%% 【08】 拟合用的读数和留出的一点
t = 0:2:8;
y = [19.8 25.4 32 40.6 52.2];
[p,~,mu] = polyfit(t,y,2);
x = 0:0.01:8;
ax = axes(figure);
plot(ax,x,polyval(p,x,[],mu),t,y,'o',3,28.4,'d', ...
    'LineWidth',3,'MarkerSize',13)
style301(ax,'第 3 分钟的读数没有参加拟合','t','T', ...
    [-0.8 9],[-6 62],0:8,0:10:60)
legend(ax,{'二次模型','参与拟合','独立核对'}, ...
    'Location','north','FontSize',20)
fprintf('at 3 min = %.2f degC\n',polyval(p,3,[],mu))

%% 【09】 电压曲线与水平切线
t = 0:0.01:3;
U = (4-t).*(2+t);
ax = axes(figure);
plot(ax,t,U,[0 3],[9 9],'--',1,9,'o','LineWidth',3,'MarkerSize',12)
style301(ax,'切线水平，电压并未保持在 9 伏','t','U', ...
    [-0.25 3.3],[-1 11],0:0.5:3,0:10)
lg = legend(ax,{'电压','切线','切点'},'FontSize',20);
lg.Units = 'normalized';
lg.Position(1:2) = [0.62 0.30];
fprintf('U at t = 0,1,2 s   %g %g %g V\n',U([1 101 201]))
