%% 【01】 L41　由导数的符号核对曲线走势
ax = axes(figure);
x = 0.5:0.005:6;
y = cos(x)+log(x);
d = -sin(x)+1./x;
f = plot(ax,x,y,'Color','#125D96','LineWidth',3);
hold(ax,'on')
g = plot(ax,x,d,'--','Color','#B74709','LineWidth',3);
style301(ax,'导函数在横轴下方时，原函数在下降','x','y', ...
    [-0.25 6.35],[-0.8 3.2],1:6,-0.5:0.5:3)
legend(ax,[f g],{'原函数','导函数'},'Location','north','FontSize',20)
u = [1 2 3];
fprintf('x = %d    slope = % .5f\n',[u;-sin(u)+1./u])

%% 【02】 L42　同一条曲线上的两条切线
ax = axes(figure);
x = 0.75:0.0025:3;
y = log(x)./x.^2;
a = sqrt(exp(1));
b = log(a)/a^2;
f = plot(ax,x,y,'Color','#125D96','LineWidth',3);
hold(ax,'on')
u = [0.8 1.34];
g = plot(ax,u,u-1,'--','Color','#B74709','LineWidth',3);
v = [1.1 2.95];
k = plot(ax,v,[b b],':','Color','#007365','LineWidth',4);
plot(ax,[1 a],[0 b],'ko','MarkerFaceColor','k','MarkerSize',9)
style301(ax,'一条切线向上倾斜，另一条水平','x','y', ...
    [-0.12 3.18],[-0.58 0.44],0.5:0.5:3,-0.5:0.1:0.4)
legend(ax,[f g k],{'原函数','斜率为 1','斜率为 0'}, ...
    'Location','southeast','FontSize',20)
fprintf('x = %.5f    y = %.5f\n',[1 a;0 b])
