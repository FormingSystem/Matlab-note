%% 【01】 同一峰值与两种计时起点
fig = figure;
ax = axes(fig);
v = @(t) 2+0.5*sin(2*pi*t);
t = 0:0.0025:1;
p = plot(ax,t,v(t),'-',t,v(t-0.25),'--',t,v(t+0.25),'-.',LineWidth=3.5);
colororder(ax,{'#1463A0','#B94A0C','#007965'})
style901(ax,'原信号与晚到信号按原时钟，晚采曲线从采集启动计时','t (s)','电压 (V)', ...
    [-0.08 1.08],[-0.27 2.95],0:0.25:1,0:0.5:2.5)
legend(ax,p,{'原信号 v(t)','晚到 v(t − 0.25)','晚采 v(t + 0.25)'}, ...
    Location='north',Orientation='horizontal',FontSize=21)
q = 0:0.25:1;
fprintf('%.2f  %.2f  %.2f  %.2f\n',[q;v(q);v(q-0.25);v(q+0.25)])

%% 【02】 余弦的纵向与横向伸缩
fig = figure;
ax = axes(fig);
x = linspace(0,2*pi,801);
plot(ax,x,cos(x),'-',x,2*cos(x),'--',x,cos(2*x),'-.',LineWidth=3.5)
colororder(ax,{'#1463A0','#B94A0C','#007965'})
style901(ax,'乘在余弦外面与乘在角度上','x (rad)','y', ...
    [-0.52 6.85],[-2.36 2.7],(0:4)*pi/2,-2:2)
xticklabels(ax,{'','','π','','2π'})
text(ax,[pi/2-0.12 3*pi/2+0.12],[-0.35 -0.35],{'π/2','3π/2'}, ...
    HorizontalAlignment='center',FontSize=20)
legend(ax,{'cos(x)','2 cos(x)','cos(2x)'}, ...
    Location='north',Orientation='horizontal',FontSize=21)
q = (0:2)*pi/2;
fprintf('%.4f  %5.2f  %5.2f  %5.2f\n',[q;cos(q);2*cos(q);cos(2*q)])

%% 【03】 平方根图像的两种反射
fig = figure;
ax = axes(fig);
u = linspace(0,2,401);
x = u.^2;
plot(ax,x,sqrt(x),'-',x,-sqrt(x),'--',-x,sqrt(x),'-.',LineWidth=3.5)
colororder(ax,{'#1463A0','#B94A0C','#007965'})
style901(ax,'把平方根图像分别沿横轴和纵轴翻转','x','y', ...
    [-4.4 4.4],[-2.35 2.7],-4:4,-2:2)
legend(ax,{'sqrt(x)','−sqrt(x)','sqrt(−x)'}, ...
    Location='southwest',FontSize=21)
q = [0 1 4];
fprintf('%d  %d  %2d  %2d\n',[q;sqrt(q);-sqrt(q);-q])

%% 【04】 负横系数改变端点方向
fig = figure;
ax = axes(fig);
u = linspace(0,3,601).^2;
x = 1-u/2;
y = 3-2*sqrt(u);
plot(ax,x,y,Color='#1463A0',LineWidth=3.5)
hold(ax,'on')
s = [0 1 4];
a = 1-s/2;
b = 3-2*sqrt(s);
plot(ax,a,b,'o',Color='#B94A0C',MarkerFaceColor='#B94A0C',MarkerSize=13)
hold(ax,'off')
style901(ax,'把平方根的起点移到 (1, 3)，曲线向左延伸','x','y', ...
    [-3.8 1.48],[-3.45 3.6],[-3:0 0.5 1],-3:3)
fprintf('%d  %4.1f  %2d\n',[s;a;b])

%% 【05】 周期模型与独立核查点
fig = figure;
ax = axes(fig);
v = @(t) 2+1.2*sin(2*pi*(t-1)/4);
t = 0:0.01:8;
q = 1.5;
test = 2.87;
a = plot(ax,t,v(t),Color='#1463A0',LineWidth=3.5);
hold(ax,'on')
b = plot(ax,q,test,'d',Color='#B94A0C',LineWidth=3,MarkerSize=19);
hold(ax,'off')
style901(ax,'两个周期内的预测曲线与一笔独立模拟读数','t (s)','电压 (V)', ...
    [-0.55 8.52],[-0.35 3.85],[0 1 1.5 2:8],[0 0.8 2 3.2])
legend(ax,[a b],{'模型预测','核查点'},Location='north', ...
    Orientation='horizontal',FontSize=21)
fprintf('%.2f  %.2f  %.4f  %.4f\n',[q test v(q) abs(test-v(q))])

%% 【06】 先取函数值还是先取绝对值
fig = figure;
ax = axes(fig);
f = @(x) x-1;
x = -2:3;
plot(ax,x,abs(f(x)),'-',x,f(abs(x)),'--',LineWidth=4)
style901(ax,'从 x = 1 起，两条折线重合','x','y', ...
    [-2.32 3.36],[-1.53 3.65],-2:3,-1:3)
yticklabels(ax,{'','','','2','3'})
text(ax,[-0.17 -0.17],[-1 1],{'−1','1'},HorizontalAlignment='right',FontSize=20)
legend(ax,{'abs(f(x))','f(abs(x))'},Location='northeast', ...
    Orientation='horizontal',FontSize=21)
q = -2:2;
fprintf('%2d  %d  %2d\n',[q;abs(f(q));f(abs(q))])

%% 【07】 沿折线读取两个函数
fig = figure;
ax = axes(fig);
x = [-2 0 2 4];
f = [2 0 1 3];
g = [0 1 3 0];
a = plot(ax,x,f,'-o',Color='#1463A0',MarkerFaceColor='#1463A0', ...
    MarkerSize=12,LineWidth=3.5);
hold(ax,'on')
b = plot(ax,x,g,'--d',Color='#B94A0C',MarkerFaceColor='#B94A0C', ...
    MarkerSize=12,LineWidth=3.5);
hold(ax,'off')
style901(ax,'读图练习　相邻标记之间都是直线段','x','y', ...
    [-2.45 4.4],[-0.44 3.65],-2:4,0:0.5:3)
yticklabels(ax,{'','0.5','','1.5','2','2.5','3'})
text(ax,-0.19,1.03,'1',HorizontalAlignment='right',FontSize=20)
legend(ax,[a b],{'f','g'},Location='north',Orientation='horizontal',FontSize=22)
fprintf('%2d  %d  %d\n',[x;f;g])

%% 【08】 从延迟启动到限幅
fig = figure;
ax = axes(fig);
t = 0:7;
v = min(6,2*max(0,t-2));
plot(ax,t,v,'-o',Color='#1463A0',MarkerFaceColor='#1463A0', ...
    MarkerSize=11,LineWidth=3.5)
style901(ax,'2 s 时开始上升，5 s 时达到 6 V','t (s)','电压 (V)', ...
    [-0.51 7.5],[-0.7 6.85],0:7,0:6)
fprintf('%d  %d\n',[t;v])
