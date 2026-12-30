%% 【01】 水平弹簧与位移方向
fig = figure('WindowStyle','normal','Color','w','Position',[40 40 1280 720]);
set(fig,'PaperUnits','inches','PaperPosition',[0 0 16 9])
ax = axes(fig,'Position',[0.04 0.05 0.92 0.85],'FontName','Microsoft YaHei');
hold(ax,'on')
axis(ax,[-10 10 -5 5])
axis(ax,'equal')
axis(ax,'off')
title(ax,'水平振子的位置坐标','FontSize',27,'FontWeight','bold','Color','#16304A')
plot(ax,[-9 -9 9],[3 -1.5 -1.5],'-','Color','#223F5F','LineWidth',5)
u = linspace(0,1,501);
plot(ax,-9+10*u,0.5+0.6*sin(16*pi*u),'-','Color','#12639A','LineWidth',4)
rectangle(ax,'Position',[1 -1.45 3 3.9],'FaceColor','#D9EAF7','LineWidth',3)
text(ax,2.5,0.5,'滑块','FontSize',23,'HorizontalAlignment','center')
plot(ax,[0 0],[-3 3.6],'--','Color','#A43A10','LineWidth',3)
text(ax,0,4.15,'平衡位置','Color','#A43A10','FontSize',22,'HorizontalAlignment','center')
text(ax,-4.5,2.1,'弹簧','FontSize',22)
quiver(ax,-9,-3,18,0,0,'LineWidth',3,'MaxHeadSize',0.09,'Color','#223F5F')
text(ax,0,-3.6,'0','FontSize',21,'HorizontalAlignment','center')
text(ax,7,-3.8,'x / cm','FontSize',23)
fprintf('x = 0 at equilibrium; positive to the right\n')

%% 【02】 一周期内的速度和加速度
fig = figure;
t = linspace(0,2*pi,1001);
v = 3*sin(t)+4*cos(t);
a = 3*cos(t)-4*sin(t);
for k = 1:2
    ax = axes(fig);
    if k == 1
        plot(ax,t,v,'LineWidth',3)
        style301(ax,'速度  v  (cm/s)','t / s','v',[-0.3 6.65],[-6 6],0:6,-5:2.5:5)
    else
        plot(ax,t,a,'Color','#B53D12','LineWidth',3)
        style301(ax,'加速度  a  (cm/s²)','t / s','a',[-0.3 6.65],[-6 6],0:6,-5:2.5:5)
    end
    ax.Position = [0.067+0.5*(k-1) 0.12 0.364 0.73];
end
fprintf('t = 0   v = %g   a = %g\n',v(1),a(1))

%% 【03】 功率对角度的响应
fig = figure;
ax = axes(fig);
b = atan(0.75);
t = linspace(0,pi/2,601);
p = 12./(cos(t)+0.75*sin(t));
plot(ax,t,p,'LineWidth',3)
hold(ax,'on')
plot(ax,[0 b b],[9.6 9.6 0],'--','Color','#C14A14','LineWidth',2.5)
plot(ax,b,9.6,'o','MarkerSize',10,'MarkerFaceColor','#C14A14','Color','#C14A14')
text(ax,b+0.05,8.6,'(0.64350, 9.6)','Color','#993D15','FontSize',21)
style301(ax,'维持同一输出所需的功率','θ','P (W)', ...
    [-0.08 1.64],[-1 17],0:0.2:1.6,0:2:16)
fprintf('min on grid: angle = %.6f   P = %.7f\n',t(p==min(p)),min(p))

%% 【04】 原点附近的振荡与远端趋势
fig = figure;
u = linspace(3/0.5,3/0.005,15001);
x = 3./u;
y = x.*sin(u);
ax = axes(fig);
plot(ax,-x,y,'-','Color','#12639A','LineWidth',2)
hold(ax,'on')
plot(ax,x,y,'-','Color','#12639A','LineWidth',2)
q = [-0.5 0 0.5];
plot(ax,q,abs(q),'--',q,-abs(q),'--','LineWidth',2,'Color','#BA4C13')
plot(ax,0,0,'ko','MarkerSize',9,'MarkerFaceColor','w','LineWidth',2)
style301(ax,'原点附近与两条界线','x','y',[-0.54 0.54],[-0.55 0.55],-0.4:0.2:0.4,-0.4:0.2:0.4)
ax.Position = [0.072 0.12 0.366 0.73];
ax = axes(fig);
t = linspace(1,30,2001);
z = t.*sin(3./t);
plot(ax,t,z,'LineWidth',3)
hold(ax,'on')
plot(ax,[0 30],[3 3],'--','Color','#BA4C13','LineWidth',2.5)
style301(ax,'向右延伸时的高度','x','y',[-1 31],[-0.2 3.4],0:5:30,0:0.5:3)
ax.Position = [0.567 0.12 0.366 0.73];
fprintf('nearest |x| = %g   at x = 30: %.7f\n',min(x),z(end))

%% 【05】 共用底边的半圆与三角形
fig = figure('WindowStyle','normal','Color','w','Position',[40 40 1280 720]);
set(fig,'PaperUnits','inches','PaperPosition',[0 0 16 9])
ax = axes(fig,'Position',[0.02 0.04 0.96 0.91],'FontName','Microsoft YaHei');
hold(ax,'on')
axis(ax,'equal')
axis(ax,[-10 10 -1 12])
axis(ax,'off')
t = pi/3;
r = 8*sin(t/2);
h = 8*cos(t/2);
u = linspace(0,pi,201);
fill(ax,r*cos(u),h+r*sin(u),[214 237 248]/255,'EdgeColor','#125F91','LineWidth',3)
fill(ax,[-r r 0],[h h 0],[252 225 198]/255,'EdgeColor','#A9420C','LineWidth',3)
plot(ax,[0 0],[0 h],'k--','LineWidth',2)
v = linspace(-t/2,t/2,81);
plot(ax,1.6*sin(v),1.6*cos(v),'Color','#223F5F','LineWidth',3)
text(ax,-r-0.7,h,'P','FontSize',23)
text(ax,r+0.35,h,'Q','FontSize',23)
text(ax,-0.18,-0.5,'R','FontSize',23)
text(ax,0.23,h+0.44,'M','FontSize',21)
text(ax,-0.24,9,'A','FontSize',26,'Color','#125F91')
text(ax,1,5,'B','FontSize',26,'Color','#A9420C')
text(ax,0.2,2,'θ','FontSize',21)
text(ax,-4.7,3.7,'8 cm','FontSize',23)
text(ax,2.7,3.7,'8 cm','FontSize',23)
fprintf('PQ = %g cm   RM = %.5f cm\n',2*r,h)

%% 【06】 同一圆心角对应的弧和弦
fig = figure('WindowStyle','normal','Color','w','Position',[40 40 1280 720]);
set(fig,'PaperUnits','inches','PaperPosition',[0 0 16 9])
ax = axes(fig,'Position',[0.02 0.04 0.96 0.91],'FontName','Microsoft YaHei');
hold(ax,'on')
axis(ax,'equal')
axis(ax,[-12 12 -7 7.5])
axis(ax,'off')
b = pi/4;
u = linspace(b,2*pi-b,401);
v = linspace(-b,b,201);
plot(ax,6*sin(u),6*cos(u),'Color','#78889B','LineWidth',2)
plot(ax,6*sin(v),6*cos(v),'Color','#B84110','LineWidth',5)
r = 6*sin(b);
h = 6*cos(b);
plot(ax,[-r r],[h h],'Color','#12639A','LineWidth',4)
plot(ax,[-r 0 r],[h 0 h],'-','Color','#223F5F','LineWidth',3)
plot(ax,[0 0],[0 h],'k--','LineWidth',2)
plot(ax,1.5*sin(v),1.5*cos(v),'Color','#223F5F','LineWidth',2.5)
text(ax,-r-0.75,h+0.32,'P','FontSize',23)
text(ax,r+0.35,h+0.32,'Q','FontSize',23)
text(ax,-0.25,-0.55,'O','FontSize',23)
text(ax,0.25,2,'θ','FontSize',22)
text(ax,0.18,h+0.49,'M','FontSize',20)
text(ax,-2.5,h-0.56,'d','FontSize',23,'Color','#12639A')
text(ax,-0.18,6.55,'s','FontSize',23,'Color','#B84110')
text(ax,2.05,1.15,'6 cm','FontSize',21)
fprintf('radius = 6 cm   angle = %.6f rad\n',2*b)

%% 【07】 在 x = 0 两侧绘制根式商
fig = figure;
ax = axes(fig);
x = linspace(1e-6,1.18,2001);
y = -3*x./(sqrt(2)*abs(sin(2*x)));
b = 3/(2*sqrt(2));
plot(ax,-x,-y,'LineWidth',3)
hold(ax,'on')
plot(ax,x,y,'Color','#B74410','LineWidth',3)
plot(ax,[0 0],[b -b],'ko','MarkerFaceColor','w','MarkerSize',11,'LineWidth',2)
style301(ax,'两侧分别取点，不跨 x = 0 连线','x','y',[-1.3 1.3],[-4 4],-1:0.25:1,-3:3)
legend(ax,{'左支','右支','极限位置'},'Location','northeast','FontSize',19)
fprintf('at x = 1e-6: %.8f   at x = -1e-6: %.8f\n',y(1),-y(1))
