%% 【01】 L79　极值点与导数零点
fig = figure;
f = @(t) sqrt(4-t.^2).*asin(t/2);
d = @(t) 1-t.*asin(t/2)./sqrt(4-t.^2);
a = fzero(d,[0 1.99]);
ax = axes(fig);
x = 2*sin((-500:500)*pi/1000);
plot(ax,x,f(x),'LineWidth',3,'Color','#125D96')
hold(ax,'on')
plot(ax,[-a a],f([-a a]),'ko','MarkerSize',9,'MarkerFaceColor','k')
plot(ax,[-2 2],[0 0],'ko','MarkerSize',9,'MarkerFaceColor','#F4B449')
style301(ax,'原函数的谷底与峰顶','x','y',[-2.3 2.3],[-1.4 1.4],-2:2,-1:0.5:1)
ax.Position = [0.069 0.12 0.36 0.73];
ax = axes(fig);
u = x(2:end-1);
plot(ax,u,d(u),'LineWidth',3,'Color','#BD440F')
hold(ax,'on')
plot(ax,[-a a],[0 0],'ko','MarkerSize',9,'MarkerFaceColor','k')
style301(ax,'导数由负转正，再由正转负','x','d',[-2.3 2.3],[-4.2 1.6],-2:2,-4:1)
ax.Position = [0.569 0.12 0.36 0.73];
fprintf('L79   a = %.4f   height = %.4f\n',a,f(a))

%% 【02】 L80　函数过零与斜率过零
fig = figure;
x = -1.6:0.002:3.6;
u = x.^2-2*x;
y = atan(u);
d = (2*x-2)./(1+u.^2);
ax = axes(fig);
plot(ax,x,y,'LineWidth',3,'Color','#125D96')
hold(ax,'on')
z = roots([1 -2 0]);
plot(ax,z,[0;0],'ko','MarkerFaceColor','#F4B449','MarkerSize',9)
plot(ax,1,atan(-1),'ko','MarkerFaceColor','k','MarkerSize',9)
style301(ax,'原函数在两处过零','x','y',[-1.6 3.6],[-1.1 1.65],-1:3,-1:0.5:1.5)
ax.Position = [0.069 0.12 0.36 0.73];
ax = axes(fig);
plot(ax,x,d,'LineWidth',3,'Color','#BD440F')
hold(ax,'on')
plot(ax,1,d(x==1),'ko','MarkerFaceColor','k','MarkerSize',9)
style301(ax,'导数在谷底处过零','x','d',[-1.6 3.6],[-2.5 2.5],-1:3,-2:2)
ax.Position = [0.569 0.12 0.36 0.73];
fprintf('L80   zeros = %g and %g   d(1) = %g\n',min(z),max(z),d(x==1))

%% 【03】 L82　反正割的两个分支约定
fig = figure;
p = 1+(0:0.002:2).^2;
x = [-fliplr(p) NaN p];
b = asec(x)/pi;
a = b;
a(x<0) = 2-b(x<0);
for j = 1:2
    ax = axes(fig);
    if j==1
        y = a;
        label = '取法 A 的负支向下倾斜';
    else
        y = b;
        label = '取法 B 的负支向上倾斜';
    end
    plot(ax,x,y,'LineWidth',3,'Color','#125D96')
    hold(ax,'on')
    plot(ax,[-1 1],[1 0],'ko','MarkerFaceColor','k','MarkerSize',9)
    plot(ax,[-2 2],y(abs(x)==2),'kd','MarkerFaceColor','#F4B449','MarkerSize',11)
    style301(ax,label,'x','y/π',[-5 5],[-0.2 1.7],-4:2:4,0:0.5:1.5)
    ax.Position = [0.069+(j-1)*0.5 0.12 0.36 0.73];
    ax.YLabel.Position = [0.33 1.76 0];
end
fprintf('L82   A(-2)/pi = %.3f   B(-2)/pi = %.3f\n',a(x==-2),b(x==-2))
