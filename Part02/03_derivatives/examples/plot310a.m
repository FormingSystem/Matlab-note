%% 【01】 U05　平方根与切线
x = (-600:400)/100;
y = sqrt(4-x);
L = 2-x/4;
ax = axes(figure);
plot(ax,x,y,x,L,'--','LineWidth',3)
hold(ax,'on')
plot(ax,0,2,'ko','MarkerSize',10,'MarkerFaceColor','k')
style301(ax,'平方根曲线与它在 x = 0 处的切线','x','y', ...
    [-6.5 4.5],[-0.4 4],-6:4,0:0.5:3.5)
legend(ax,{'平方根','切线','切点'},'Location','northeast','FontSize',20)
fprintf('x = %.1f   y = %.1f   L = %.1f\n',x(end),y(end),L(end))

%% 【02】 U06　立方根与切线
u = (-400:560)/200;
x = u.^3-8;
y = nthroot(8+x,3);
L = 2+x/12;
ax = axes(figure);
plot(ax,x,y,x,L,'--','LineWidth',3)
hold(ax,'on')
plot(ax,0,2,'ko','MarkerSize',10,'MarkerFaceColor','k')
style301(ax,'实立方根曲线与它在 x = 0 处的切线','x','y', ...
    [-17 15],[-2.5 3.8],-16:4:12,-2:3)
legend(ax,{'实立方根','切线','切点'},'Location','northwest','FontSize',20)
fprintf('x = %.1f   y = %.1f   L = %.4f\n',x(1),y(1),L(1))
