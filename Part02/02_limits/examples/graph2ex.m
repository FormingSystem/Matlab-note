%% 【01】 垂直平分线与纵轴的交点
fig = figure;
ax = axes(fig);
t = 0.5;
p = [t 2*t^2];
m = p/2;
q = (p(1)^2+p(2)^2)/(2*p(2));
x = -0.72:0.01:0.72;
plot(ax,x,2*x.^2,LineWidth=3)
hold(ax,'on')
plot(ax,[0 t],[0 p(2)],'k-',LineWidth=3)
plot(ax,[-0.3 0.7],q-[-0.3 0.7]/(2*t),LineWidth=4,Color='#C45113')
plot(ax,[0 t m(1) 0],[0 p(2) m(2) q],'ko',MarkerFaceColor='k',MarkerSize=10)
text(ax,[-0.1 t+0.05 m(1)-0.032 -0.12],[-0.08 p(2) m(2)+0.12 q-0.03], ...
    {'O','P','M','Q'},FontSize=20)
r = [-0.8 1.2];
style206(ax,'弦的中点 M 与等距点 Q','x','y',r,r,-0.5:0.25:1,-0.5:0.25:1)
fprintf('%g %g %g\n',[q;abs(q);hypot(t,p(2)-q)])

%% 【02】 平方和为 2 的四个格子
fig = figure;
ax = axes(fig);
m = [-1 -1 1 1];
n = [-1 1 -1 1];
a = m+[0;1;1;0];
b = n+[0;0;1;1];
fill(ax,a,b,[0.74 0.89 1],EdgeColor='none')
hold(ax,'on')
u = plot(ax,a([4 1 2],:),b([4 1 2],:),Color='#1467AA',LineWidth=4);
v = plot(ax,a(2:4,:),b(2:4,:),'--',Color='#B34411',LineWidth=3);
p = plot(ax,m,n,'o',Color='#1467AA',MarkerFaceColor='#1467AA',MarkerSize=11);
q = plot(ax,a(2:4,:),b(2:4,:),'o',Color='#B34411', ...
    MarkerFaceColor='w',LineWidth=2.5,MarkerSize=11);
boxXY = [-1.5 2.5];
style206(ax,'平方和为 2 的四个格子','x','y',boxXY,boxXY,-1:2,-1:2)
% 与格边重合的轴段留空，以免黑线穿过空心点。
ink = ax.XColor;
ax.XColor = 'none';
ax.YColor = 'none';
for label = [ax.XLabel ax.YLabel]
    label.Visible = 'off';
    at = label.Position;
    text(ax,at(1),at(2),label.String,Color=ink,Clipping='off', ...
        FontSize=23,FontWeight='bold',Tag='axisLetter')
end
w = [-1.5 -1 NaN 0 1 NaN 2 2.5];
plot(ax,w,0*w,0*w,w,Color=ink,LineWidth=1.5)
uistack([p;q(:)],'top')
leg = legend(ax,[u(1) v(1) p q(1)], ...
    {'取边上非端点','舍边上非端点','取该顶点','舍该顶点'},FontSize=18);
leg.Units = 'normalized';
leg.Position = [0.75 0.56 0.21 0.24];
x = [-1 -0.5 0];
y = [1 1.5 1];
inside = floor(x).^2+floor(y).^2==2;
fprintf('%g %g %d\n',[x;y;inside])

%% 【03】 平方差为 5 的四个格子
fig = figure;
ax = axes(fig);
m = [-3 -3 3 3];
n = [-2 2 -2 2];
a = m+[0;1;1;0];
b = n+[0;0;1;1];
fill(ax,a,b,[0.74 0.89 1],EdgeColor='none')
hold(ax,'on')
u = plot(ax,a([4 1 2],:),b([4 1 2],:),Color='#1467AA',LineWidth=4);
v = plot(ax,a(2:4,:),b(2:4,:),'--',Color='#B34411',LineWidth=3);
p = plot(ax,m,n,'o',Color='#1467AA',MarkerFaceColor='#1467AA',MarkerSize=11);
q = plot(ax,a(2:4,:),b(2:4,:),'o',Color='#B34411', ...
    MarkerFaceColor='w',LineWidth=2.5,MarkerSize=11);
boxXY = [-3.7 4.7];
style206(ax,'平方差为 5 的四个格子','x','y',boxXY,boxXY,-3:4,-3:4)
leg = legend(ax,[u(1) v(1) p q(1)], ...
    {'取边上非端点','舍边上非端点','取该顶点','舍该顶点'},FontSize=18);
leg.Units = 'normalized';
leg.Position = [0.75 0.56 0.21 0.24];
x = [3 3.5 4];
y = [-2 -1.5 -1.5];
inside = floor(x).^2-floor(y).^2==5;
fprintf('%g %g %d\n',[x;y;inside])

%% 【04】 和取整后等于负二或二的两条斜带
fig = figure;
ax = axes(fig);
hold(ax,'on')
x = [-4 4];
for k = [-2 2]
    y = k-x;
    fill(ax,[x fliplr(x)],[y fliplr(y)+1],[0.74 0.89 1],EdgeColor='none')
    u = plot(ax,x,y,Color='#1467AA',LineWidth=4);
    v = plot(ax,x,y+1,'--',Color='#B34411',LineWidth=3);
end
boxXY = [-3.6 3.6];
style206(ax,'两条斜带沿直线向两端延伸','x','y',boxXY,boxXY,-3:3,-3:3)
ax.Layer = 'top';
leg = legend(ax,[u v],{'包含下边界','不含上边界'},FontSize=18);
leg.Units = 'normalized';
leg.Position = [0.75 0.67 0.21 0.13];
x = [-1 1 1];
y = [-1 1 2];
inside = floor(x+y).^2==4;
fprintf('%g %g %d\n',[x;y;inside])

%% 【05】 取整后和为零的格子向两端延伸
fig = figure;
ax = axes(fig);
m = -4:4;
n = -m;
a = m+[0;1;1;0];
b = n+[0;0;1;1];
fill(ax,a,b,[0.74 0.89 1],EdgeColor='none')
hold(ax,'on')
u = plot(ax,a([4 1 2],:),b([4 1 2],:),Color='#1467AA',LineWidth=4);
v = plot(ax,a(2:4,:),b(2:4,:),'--',Color='#B34411',LineWidth=3);
p = plot(ax,m,n,'o',Color='#1467AA',MarkerFaceColor='#1467AA',MarkerSize=11);
q = plot(ax,a(2:4,:),b(2:4,:),'o',Color='#B34411', ...
    MarkerFaceColor='w',LineWidth=2.5,MarkerSize=11);
boxXY = [-3.5 4.5];
style206(ax,'取整后和为零的格子向两端延伸','x','y',boxXY,boxXY,-3:4,-3:4)
% 与格边重合的轴段留空，以免黑线穿过空心点。
ink = ax.XColor;
ax.XColor = 'none';
ax.YColor = 'none';
for label = [ax.XLabel ax.YLabel]
    label.Visible = 'off';
    at = label.Position;
    text(ax,at(1),at(2),label.String,Color=ink,Clipping='off', ...
        FontSize=23,FontWeight='bold',Tag='axisLetter')
end
w = [-3.5 0 NaN 2 4.5];
plot(ax,w,0*w,0*w,w,Color=ink,LineWidth=1.5)
uistack([p;q(:)],'top')
leg = legend(ax,[u(1) v(1) p q(1)], ...
    {'取边上非端点','舍边上非端点','取该顶点','舍该顶点'},FontSize=18);
leg.Units = 'normalized';
leg.Position = [0.75 0.56 0.21 0.24];
x = [-1 0 0];
y = [1 1 0];
inside = floor(x)+floor(y)==0;
fprintf('%g %g %d\n',[x;y;inside])

%% 【06】 图像与对角线的交点
fig = figure;
ax = axes(fig);
x = 0:0.01:4;
plot(ax,x,4-x,LineWidth=4)
hold(ax,'on')
plot(ax,x,x,'--',LineWidth=4)
plot(ax,2,2,'ko',MarkerSize=12,MarkerFaceColor='k')
r = [-0.6 4.7];
style206(ax,'不动点处的输入与输出相等','x','y',r,r,0:4,0:4)
leg = legend(ax,{'y = 4 - x','y = x','(2, 2)'},FontSize=19);
leg.Units = 'normalized';
leg.Position = [0.76 0.56 0.19 0.22];
z = [0 2 4];
fprintf('%g %g %2g\n',[z;4-z;4-2*z])

%% 【07】 角平分线与交点轨迹
fig = figure;
ax = axes(fig);
h = 3;
s = hypot(2,h);
p = [2*s 4*h]/(4+s);
plot(ax,[-2 0 2 -2],[0 h 0 0],'k-',LineWidth=3)
hold(ax,'on')
plot(ax,[-2 p(1)],[0 p(2)],'--',LineWidth=4,Color='#1467AA')
u = linspace(2/3,2,601);
v = sqrt((3*u-2).*(u+2));
plot(ax,u,v,LineWidth=4,Color='#C45113')
plot(ax,u([1 end]),v([1 end]),'o',Color='#C45113', ...
    MarkerSize=12,LineWidth=3,MarkerFaceColor='w')
plot(ax,p(1),p(2),'ko',MarkerSize=10,MarkerFaceColor='k')
text(ax,[-0.3 -2.2 2.1 p(1)+0.18],[h+0.1 -0.22 -0.22 p(2)], ...
    {'A','B','C','P'},FontSize=20)
r = [-2.5 4.6];
style206(ax,'蓝虚线平分角 B，橙色曲线只取两空圈之间','x','y',r,r,-2:4,-2:4)
fprintf('%.5f %.5f\n',p)

%% 【08】 对径温差与传感器的位置
fig = figure;
ax = axes(fig);
a = 0:180;
d = 4*cosd(a-15);
plot(ax,a,d,LineWidth=4)
hold(ax,'on')
t = 0:60:120;
plot(ax,t,4*cosd(t-15),'ko',MarkerSize=11,MarkerFaceColor='k')
plot(ax,105,0,'o',MarkerSize=14,MarkerFaceColor='#C45113',Color='#C45113')
style206(ax,'三个黑点是配对读数，橙点由模型给出','θ (°)','D (℃)', ...
    [-14 192],[-5 5],0:15:180,-4:4)
k = find(d==0);
fprintf('%g %g %g\n',[k;a(k);d(k)])
