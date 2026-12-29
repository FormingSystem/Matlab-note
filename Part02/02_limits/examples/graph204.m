%% 【01】 误差小于 1
fig = figure;
ax = axes(fig);
x = [0.75 2 NaN 2 3.75];
l = plot(ax,x,2*x-1,LineWidth=3);
hold(ax,'on')
u = [1.5 2.5];
b = [2 4];
for j = 1:2
    plot(ax,[0 u(j) u(j)],[b(j) b(j) 0],'--', ...
        Color='#A44500',LineWidth=2.2)
end
plot(ax,2,3,'o',Color=l.Color,MarkerFaceColor='w', ...
    MarkerSize=16,LineWidth=3)
p = plot(ax,2,6,'o',Color=l.Color,MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'误差小于 1','x','y', ...
    [-0.4 4.5],[-0.72 7.2],[0 1 u(1) 2 u(2) 3 4],[0 1 b(1) 3 b(2) 5 6])
fprintf('%g %g %g\n',u,p.YData)

%% 【02】 误差小于 0.5
fig = figure;
ax = axes(fig);
x = [0.75 2 NaN 2 3.75];
l = plot(ax,x,2*x-1,LineWidth=3);
hold(ax,'on')
u = [1.75 2.25];
b = [2.5 3.5];
for j = 1:2
    plot(ax,[0 u(j) u(j)],[b(j) b(j) 0],'--', ...
        Color='#A44500',LineWidth=2.2)
end
plot(ax,2,3,'o',Color=l.Color,MarkerFaceColor='w', ...
    MarkerSize=16,LineWidth=3)
p = plot(ax,2,6,'o',Color=l.Color,MarkerFaceColor=l.Color,MarkerSize=13);
style902(ax,'误差小于 0.5','x','y', ...
    [-0.4 4.5],[-0.72 7.2],[0 1 u(1) 2 u(2) 3 4],[0 1 b(1) 3 b(2) 5 6])
fprintf('%g %g %g\n',u,p.YData)

%% 【03】 三次曲线上的局部问题
fig = figure;
ax = axes(fig);
x = linspace(-2.9,2.9,581);
y = x.^3-6*x+8;
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
uGuide = [-3.4 -0.36 NaN 0 3.5];
for bGuide = [2.5 3.5]
    plot(ax,uGuide,bGuide*ones(size(uGuide)),'--',Color='#A44500',LineWidth=2)
end
plot(ax,1,3,'o',MarkerFaceColor=l.Color,MarkerSize=12)
style902(ax,'先找横坐标为 1 的位置','x','y', ...
    [-3.4 3.5],[-1.8 17],-3:3,[0 2.5 3.5 6 12 15])
fprintf('%.1f %.1f\n',x(391),y(391))

%% 【04】 把中心移到原点再看两侧
fig = figure;
ax = axes(fig);
h = linspace(-0.27,0.34,611);
E = @(h) h.^3+3*h.^2-3*h;
plot(ax,h,E(h),LineWidth=3.5)
hold(ax,'on')
u = [fzero(@(s) E(s)-0.5,[-0.25 0]) ...
     fzero(@(s) E(s)+0.5,[0 0.3])];
uGuide = [-0.31 -0.048 NaN 0 0.4];
for bGuide = [-0.5 0.5]
    plot(ax,uGuide,bGuide*ones(size(uGuide)),'--',Color='#A44500',LineWidth=2)
end
plot(ax,[u;u],[0 0;E(u)],':',Color='#196C5B',LineWidth=3)
plot(ax,u,E(u),'o',MarkerFaceColor='#A44500',MarkerSize=12)
style902(ax,'两次触边离中心有多远','h','E', ...
    [-0.31 0.4],[-0.85 1.2],[-0.25 -0.15 0 0.1 0.2 0.3], ...
    [-0.5 -0.25 0 0.25 0.5 0.75 1])
fprintf('%.6f %.1f\n',[u;E(u)])

%% 【05】 下降直线的输入边界
fig = figure;
ax = axes(fig);
x = [0.1 2.15];
plot(ax,x,7-3*x,LineWidth=3)
hold(ax,'on')
u = [0.5 1.5];
b = [5.5 2.5];
for j = 1:2
    plot(ax,[0 u(j) u(j)],[b(j) b(j) 0],'--', ...
        Color='#A44500',LineWidth=2.2)
end
plot(ax,1,4,'o',MarkerFaceColor='#14538F',MarkerSize=12)
style902(ax,'斜率为负，左右端交换高低','x','y', ...
    [-0.2 2.4],[-0.7 7.5],0:0.5:2,[0 1 2.5 4 5.5 7])
fprintf('%g %g\n',[u;b])

%% 【06】 两支都高于 4
fig = figure;
ax = axes(fig);
x = linspace(0.27,1.9,400);
u = [-fliplr(x) NaN x];
v = 1./u.^2;
l = plot(ax,u,v,LineWidth=3);
hold(ax,'on')
uGuide = [-2.2 -0.25 NaN 0 2.2];
for bGuide = 4
    plot(ax,uGuide,bGuide*ones(size(uGuide)),'--',Color='#A44500',LineWidth=2.5)
end
z = [-0.5 0.5];
plot(ax,[z;z],[0 0;4 4],':',Color='#196C5B',LineWidth=3)
plot(ax,z,[4 4],'o',MarkerFaceColor=l.Color,MarkerSize=12)
style902(ax,'在哪个范围内两支都高于 4','x','y', ...
    [-2.2 2.2],[-1.5 15],-1.5:0.5:1.5,0:2:14)
fprintf('%g %g\n',[z;1./z.^2])

%% 【07】 两支都低于 −4
fig = figure;
ax = axes(fig);
x = linspace(0.27,1.9,400);
u = [-fliplr(x) NaN x];
v = -1./u.^2;
l = plot(ax,u,v,LineWidth=3);
hold(ax,'on')
uGuide = [-2.2 -0.25 NaN 0 2.2];
for bGuide = -4
    plot(ax,uGuide,bGuide*ones(size(uGuide)),'--',Color='#A44500',LineWidth=2.5)
end
z = [-0.5 0.5];
plot(ax,[z;z],[0 0;-4 -4],':',Color='#196C5B',LineWidth=3)
plot(ax,z,[-4 -4],'o',MarkerFaceColor=l.Color,MarkerSize=12)
style902(ax,'在哪个范围内两支都低于 −4','x','y', ...
    [-2.2 2.2],[-15 1.8],-1.5:0.5:1.5,-14:2:0)
fprintf('%g %g\n',[z;-1./z.^2])

%% 【08】 折线与水平带
fig = figure;
ax = axes(fig);
x = [0.5 2 NaN 2 3.25];
y = [0.5 2 NaN 2 4.5];
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
u = [1 2.5];
b = [1 3];
for j = 1:2
    plot(ax,[0 u(j) u(j)],[b(j) b(j) 0],'--', ...
        Color='#A44500',LineWidth=2.2)
end
p = plot(ax,2,2,'o',MarkerFaceColor=l.Color,Color=l.Color,MarkerSize=13);
style902(ax,'折线与水平带','x','y', ...
    [-0.4 3.8],[-0.55 5],0:0.5:3.5,0:4)
fprintf('%g %g %g\n',u,p.YData)

%% 【09】 折线上的孔和另给的点
fig = figure;
ax = axes(fig);
x = [0.5 2 NaN 2 3.25];
y = [0.5 2 NaN 2 4.5];
l = plot(ax,x,y,LineWidth=3.5);
hold(ax,'on')
u = [1 2.5];
b = [1 3];
for j = 1:2
    plot(ax,[0 u(j) u(j)],[b(j) b(j) 0],'--', ...
        Color='#A44500',LineWidth=2.2)
end
plot(ax,2,2,'o',MarkerSize=15,MarkerFaceColor='w',Color=l.Color,LineWidth=3)
p = plot(ax,2,4,'o',MarkerFaceColor=l.Color,Color=l.Color,MarkerSize=13);
style902(ax,'折线上的孔和另给的点','x','y', ...
    [-0.4 3.8],[-0.55 5],0:0.5:3.5,0:4)
fprintf('%g %g %g\n',u,p.YData)

%% 【10】 平方根曲线的两个交点
fig = figure;
ax = axes(fig);
x = linspace(0,7.1,401);
y = sqrt(x);
plot(ax,x,y,LineWidth=3)
hold(ax,'on')
b = [1.5 2.5];
u = b.^2;
for j = 1:2
    plot(ax,[0 u(j) u(j)],[b(j) b(j) 0],'--', ...
        Color='#A44500',LineWidth=2.5)
end
plot(ax,4,2,'o',MarkerSize=12,MarkerFaceColor='#14538F')
style902(ax,'平方根曲线的两个交点','x','y', ...
    [-0.7 8],[-0.35 3.2],0:7,0:0.5:3)
fprintf('%.7g %.7g\n',u)

%% 【11】 平方曲线的两个交点
fig = figure;
ax = axes(fig);
x = linspace(0,2.7,401);
y = x.^2;
plot(ax,x,y,LineWidth=3)
hold(ax,'on')
b = [3 5];
u = sqrt(b);
for j = 1:2
    plot(ax,[0 u(j) u(j)],[b(j) b(j) 0],'--', ...
        Color='#A44500',LineWidth=2.5)
end
plot(ax,2,4,'o',MarkerSize=12,MarkerFaceColor='#14538F')
style902(ax,'平方曲线的两个交点','x','y', ...
    [-0.28 3],[-0.8 8],0:0.5:2.5,0:7)
fprintf('%.7g %.7g\n',u)

%% 【12】 先平方再找两侧交点
fig = figure;
ax = axes(fig);
x = linspace(0,6.5,301);
y = sqrt(x.^2+9);
plot(ax,x,y,LineWidth=3)
hold(ax,'on')
b = [4 6];
u = sqrt(b.^2-9);
for j = 1:2
    plot(ax,[0 u(j) u(j)],[b(j) b(j) 0],'--', ...
        Color='#A74506',LineWidth=2.5)
end
plot(ax,4,5,'o',MarkerFaceColor='#14538F',MarkerSize=11)
style902(ax,'根式曲线与两条水平边界','x','y', ...
    [-0.6 7],[-0.65 8],[0 1 2 3 4 5 6],0:7)
fprintf('%.6f %.6f\n',[u;abs(u-4)])

%% 【13】 正弦平方的局部区间
fig = figure;
ax = axes(fig);
t = linspace(0,0.5,301);
y = sin(pi*t).^2;
plot(ax,t,y,LineWidth=3)
hold(ax,'on')
b = [0.25 0.75];
u = asin(sqrt(b))/pi;
for j = 1:2
    plot(ax,[0 u(j) u(j)],[b(j) b(j) 0],'--', ...
        Color='#A74506',LineWidth=2.5)
end
plot(ax,0.25,0.5,'o',MarkerFaceColor='#14538F',MarkerSize=11)
style902(ax,'正弦平方在第一象限内的两次碰线','t','y', ...
    [-0.04 0.56],[-0.1 1.15],0:0.125:0.5,0:0.25:1)
fprintf('%.6f %.6f\n',[u;pi*u])

%% 【14】 三次式在两侧的误差
fig = figure;
ax = axes(fig);
h = linspace(0,0.125,251);
f = @(x) x.^3+2*x;
right = f(1+h)-3;
left = 3-f(1-h);
b = [0.5 0.25];
d = [0.09 0.045];
v = f(1+d)-3;
w = 3-f(1-d);
p = plot(ax,h,right,LineWidth=3);
hold(ax,'on')
q = plot(ax,h,left,'-.',Color='#A74506',LineWidth=3);
for j = 1:2
    plot(ax,[0 d(j) d(j)],[b(j) b(j) 0],'--', ...
        Color='#247258',LineWidth=2.5)
end
style902(ax,'离开 1 同样远，哪侧误差更大','h','E', ...
    [-0.01 0.14],[-0.07 0.78],[0 0.045 0.09 0.125],[0 0.25 0.5 0.7])
leg = legend(ax,[p q],{'向右','向左'},FontSize=20);
leg.Units = 'normalized';
leg.Position = [0.26 0.68 0.14 0.13];
fprintf('%.3f %.6f %.6f\n',[d;v;w])

%% 【15】 指数商的两档误差
fig = figure;
ax = axes(fig);
h = linspace(0.002,0.28,301);
right = expm1(h);
left = -expm1(-h);
b = [0.25 0.125];
d = [0.20 0.11];
v = expm1(d);
w = -expm1(-d);
p = plot(ax,h,right,LineWidth=3);
hold(ax,'on')
q = plot(ax,h,left,'-.',Color='#A74506',LineWidth=3);
for j = 1:2
    plot(ax,[0 d(j) d(j)],[b(j) b(j) 0],'--', ...
        Color='#247258',LineWidth=2.5)
end
style902(ax,'指数商在零点两侧的绝对误差','h','E', ...
    [-0.02 0.31],[-0.035 0.37],[0 0.11 0.2 0.28],[0 0.125 0.25 0.33])
leg = legend(ax,[p q],{'向右','向左'},FontSize=20);
leg.Units = 'normalized';
leg.Position = [0.26 0.68 0.14 0.13];
fprintf('%.3f %.6f %.6f\n',[d;v;w])

%% 【16】 对数倒数的右侧阈值
fig = figure;
ax = axes(fig);
h = linspace(0.01,0.125,501);
y = 1./log1p(h);
plot(ax,h,y,LineWidth=3)
hold(ax,'on')
M = 20;
d = expm1(1/M);
plot(ax,[0 d d],[M M 0],'--',Color='#A74506',LineWidth=2.5)
style902(ax,'沿右侧曲线寻找高度 20','h','y', ...
    [-0.01 0.14],[-6 72],0:0.025:0.125,0:20:60)
fprintf('%.7f %.4f\n',d,1/log1p(0.05))

%% 【17】 两条分支跨过两道阈值
fig = figure;
ax = axes(fig);
h = linspace(0.03,0.17,501);
y = 1./sin(2*h).^2;
plot(ax,[-fliplr(h) NaN h],[fliplr(y) NaN y],LineWidth=3)
hold(ax,'on')
M = [25 100];
d = asin(1./sqrt(M))/2;
for j = 1:2
    z = d(j);
    u = [-z -z -0.027 NaN 0 z z];
    v = [0 M(j) M(j) NaN M(j) M(j) 0];
    plot(ax,u,v,'--',Color='#A74506',LineWidth=2.5)
end
style902(ax,'正弦平方的倒数与两条水平线','x','y', ...
    [-0.19 0.19],[-14 172],(-3:3)/20,[0 25 50 75 100 125 150])
fprintf('%g %.7f\n',[M;d])

%% 【18】 加热功率的正负偏差
fig = figure;
ax = axes(fig);
u = linspace(-70,70,401);
h = u/1000;
v = 16*h+h.^2;
plot(ax,u,v,LineWidth=3)
hold(ax,'on')
b = [-0.8 0.8];
d = sqrt(64+b)-8;
p = 1000*d;
plot(ax,[-12 p(1) p(1)],[-0.8 -0.8 -0.2],'--', ...
    Color='#A74506',LineWidth=2.5)
plot(ax,[0 p(2) p(2)],[0.8 0.8 0],'--', ...
    Color='#A74506',LineWidth=2.5)
style902(ax,'以 6 瓦和 80 摄氏度为基准','u','v', ...
    [-78 78],[-1.3 1.3],[-70 -50 -25 0 25 50 70],-0.8:0.4:0.8)
set(findobj(ax,Tag='origin'),'Position',[2 -0.045 0],'HorizontalAlignment','left')
fprintf('%.6f %.6f\n',[6+d;p])

%% 【19】 斜率符号与误差带
fig = figure;
ax = axes(fig);
u = [-1.4 1.4];
plot(ax,u,u,LineWidth=3)
hold(ax,'on')
plot(ax,u,-u,'-.',Color='#A74506',LineWidth=3)
for s = [-1 1]
    a = [-1 -0.36 NaN 0 1];
    b = s*[1 1 NaN 1 1];
    plot(ax,a,b,'--',Color='#247258',LineWidth=2)
    plot(ax,b,a,'--',Color='#247258',LineWidth=2)
end
style902(ax,'直线在误差带的哪一边碰线','u','v', ...
    [-2.3 2.3],[-1.85 1.85],[-1 0 1],[-1 0 1])
text(ax,1.46,1.35,'正斜率',FontSize=20,Color='#14538F')
text(ax,1.46,-1.35,'负斜率',FontSize=20,Color='#A74506')
set(findobj(ax,Tag='origin'),'Position',[-0.025 -0.29 0], ...
    'VerticalAlignment','middle')
r = [-1 1];
fprintf('%d %d %d\n',[r;r;-r])

%% 【20】 三次函数在中心两侧的偏差
fig = figure;
ax = axes(fig);
h = linspace(-0.14,0.14,561);
v = h.*(h.^2+3*h+5);
p = plot(ax,h,v,LineWidth=3);
hold(ax,'on')
uGuide = [-0.15 -0.022 NaN 0 0.15];
for bGuide = [-0.5 0.5]
    plot(ax,uGuide,bGuide*ones(size(uGuide)),'--',Color='#B44B00',LineWidth=2);
end
u = [-0.09 0.09];
w = u.*(u.^2+3*u+5);
q = plot(ax,u,w,'o',MarkerSize=8,Color='#006B64', ...
    MarkerFaceColor='#006B64');
style902(ax,'离中心一样远，哪一侧先到边界？','h','y', ...
    [-0.15 0.15],[-0.85 0.85],[-4:-2 0:4]*0.03,-0.75:0.25:0.75)
fprintf('%g %.6f\n',[u;w])
