%% 【01】 三个档位的电压
fig = figure;
ax = axes(fig);
x = [0 1 2];
u = [1 2 5];
plot(ax,x,u,'o',Color='#104E7A',MarkerSize=15,MarkerFaceColor='#1678AB')
style901(ax,'三个档位各有一个读数','x','U (V)', ...
    [-0.2 2.35],[-0.7 5.9],0:2,0:5)
disp([x.' u.'])

%% 【02】 采样点、折线与模型曲线
fig = figure;
ax = axes(fig);
t = [0 1 2];
u = [1 2 5];
f = @(t) 1+t.^2;
a = plot(ax,t,u,'--',Color='#B94A0C',LineWidth=3);
hold(ax,'on')
b = fplot(ax,f,[0 2],Color='#1463A0',LineWidth=3);
c = plot(ax,t,u,'ko',MarkerSize=13,MarkerFaceColor='k');
q = 0.5;
v = interp1(t,u,q,'linear');
plot(ax,q,v,'d',Color=a.Color,MarkerFaceColor=a.Color,MarkerSize=10)
plot(ax,q,f(q),'o',Color=b.Color,MarkerFaceColor=b.Color,MarkerSize=10)
text(ax,q-0.04,v+0.32,sprintf('%.2f V',v), ...
    Color=a.Color,FontSize=22,HorizontalAlignment='right')
text(ax,q+0.04,f(q)-0.32,sprintf('%.2f V',f(q)),Color=b.Color,FontSize=22)
hold(ax,'off')
style901(ax,'通过同样的三点，半秒处的估计值不同','t (s)','U (V)', ...
    [-0.2 2.35],[-0.7 5.9],0:0.5:2,0:5)
legend(ax,[c a b],{'采样点','折线','模型曲线'}, ...
    Location='north',Orientation='horizontal',FontSize=20)
disp([q v f(q)])

%% 【03】 同一条竖线与圆的两个交点
fig = figure;
ax = axes(fig);
f = @(x) sqrt(1-x.^2);
fplot(ax,f,[-1 1],Color='#1463A0',LineWidth=3)
hold(ax,'on')
fplot(ax,@(x) -f(x),[-1 1],Color='#158173',LineWidth=3)
x = 0.6;
y = [f(x) -f(x)];
plot(ax,[x x],[-1.17 1.17],'--',Color='#B94A0C',LineWidth=2.5)
plot(ax,[x x],y,'o',Color='#B94A0C',MarkerFaceColor='#B94A0C',MarkerSize=13)
text(ax,0.76,0.85,sprintf('(%.1f, %.1f)',x,y(1)),FontSize=22)
text(ax,0.76,-0.85,sprintf('(%.1f, %.1f)',x,y(2)),FontSize=22)
hold(ax,'off')
span = [-1.3 1.3];
style901(ax,'竖线 x = 0.6 与单位圆交于两点','x','y', ...
    span,span,[-0.4 0 0.4],[-0.4 0 0.4])
disp([x y(1); x y(2)])

%% 【04】 绝对值函数的两段直线
fig = figure;
ax = axes(fig);
x = -2:2;
y = abs(x);
plot(ax,x,y,'-o',Color='#1463A0',LineWidth=3, ...
    MarkerFaceColor='#1463A0',MarkerSize=11)
style901(ax,'绝对值函数在原点转向','x','y', ...
    [-2.4 2.4],[-0.36 2.38],-2:2,0:2)
disp([x;y])

%% 【05】 向下取整的三个台阶
fig = figure;
ax = axes(fig);
hold(ax,'on')
for k = 0:2
    plot(ax,[k k+1],[k k],Color='#1463A0',LineWidth=4)
end
x = 0:2;
y = floor(x);
a = plot(ax,x,y,'o',Color='#1463A0',MarkerSize=15,MarkerFaceColor='#1463A0');
b = plot(ax,x+1,y,'o',Color='#1463A0',MarkerSize=15,MarkerFaceColor='w',LineWidth=2.5);
hold(ax,'off')
style901(ax,'向下取整，每一段都左闭右开','x','y', ...
    [-0.3 3.4],[-0.4 2.5],0:3,0:2)
legend(ax,[a b],{'取到','不取'},Location='north',Orientation='horizontal',FontSize=20)
disp([x.' (x+1).' y.'])

%% 【06】 P1 从图读出分段规则
fig = figure;
ax = axes(fig);
plot(ax,[-2 0],[2 0],[0 2],[1 1],Color='#1463A0',LineWidth=3)
hold(ax,'on')
x = [-2 0 2];
y = [2 1 1];
a = plot(ax,x,y,'o',Color='#1463A0',MarkerSize=15,MarkerFaceColor='#1463A0');
b = plot(ax,0,0,'o',Color='#1463A0',MarkerSize=15,MarkerFaceColor='w',LineWidth=2.5);
hold(ax,'off')
style901(ax,'P1　读出每一段的范围和端点','x','y', ...
    [-2.4 2.4],[-0.36 2.38],-2:2,0:2)
legend(ax,[a b],{'取到','不取'},Location='northeast',FontSize=20)
disp([x.' y.'])
