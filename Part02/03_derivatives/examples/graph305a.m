%% 【01】 心脏线在纵轴上的切点
ax = axes(figure);
a = 0; b = 1; m = 1;
xBox = [-3.5 3.5]; yBox = [-1.8 1.8];
[X,Y] = meshgrid(linspace(xBox(1),xBox(2),1201), ...
                 linspace(yBox(1),yBox(2),681));
Z = X.^2+Y.^2-(X.^2+Y.^2-X).^2;
contour(ax,X,Y,Z,[0 0],'LineColor',[0 0.36 0.72],'LineWidth',3)
hold(ax,'on')
u = [-1.5 0.62];
plot(ax,u,b+m*(u-a),'--','Color',[0.84 0.26 0.04],'LineWidth',3)
plot(ax,a,b,'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'心脏线在纵轴上的切点','x','y',xBox,yBox,-3:0.5:3,-1.5:0.5:1.5)
fprintf('P: %.4f %.4f   m = %.5f\n',a,b,m)

%% 【02】 蚌线右上方的一条切线
ax = axes(figure);
a = 2*sqrt(5); b = 2; m = -2*sqrt(5)/13;
xBox = [-8.5 8.5]; yBox = [-4.4 4.4];
[X,Y] = meshgrid(linspace(xBox(1),xBox(2),1201), ...
                 linspace(yBox(1),yBox(2),681));
Z = X.^2.*Y.^2-(Y+2).^2.*(9-Y.^2);
contour(ax,X,Y,Z,[0 0],'LineColor',[0 0.36 0.72],'LineWidth',3)
hold(ax,'on')
u = [1 8];
plot(ax,u,b+m*(u-a),'--','Color',[0.84 0.26 0.04],'LineWidth',3)
plot(ax,a,b,'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'蚌线右上方的一条切线','x','y',xBox,yBox,-8:2:8,-4:4)
fprintf('P: %.4f %.4f   m = %.5f\n',a,b,m)

%% 【03】 双纽线右环上方的水平切线
ax = axes(figure);
a = sqrt(6); b = sqrt(2); m = 0;
xBox = [-4.8 4.8]; yBox = [-2.5 2.5];
[X,Y] = meshgrid(linspace(xBox(1),xBox(2),1201), ...
                 linspace(yBox(1),yBox(2),681));
Z = (X.^2+Y.^2).^2-16*(X.^2-Y.^2);
contour(ax,X,Y,Z,[0 0],'LineColor',[0 0.36 0.72],'LineWidth',3)
hold(ax,'on')
u = [0.65 4.5];
plot(ax,u,b+m*(u-a),'--','Color',[0.84 0.26 0.04],'LineWidth',3)
plot(ax,a,b,'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'双纽线右环上方的水平切线','x','y',xBox,yBox,-4:4,-2:0.5:2)
fprintf('P: %.4f %.4f   m = %.5f\n',a,b,m)

%% 【04】 下方闭环的水平切线
ax = axes(figure);
a = 0; b = -3; m = 0;
xBox = [-8.1 8.1]; yBox = [-4.2 4.2];
[X,Y] = meshgrid(linspace(xBox(1),xBox(2),1201), ...
                 linspace(yBox(1),yBox(2),681));
Z = Y.^2.*(Y.^2-9)-X.^2.*(X.^2-10);
contour(ax,X,Y,Z,[0 0],'LineColor',[0 0.36 0.72],'LineWidth',3)
hold(ax,'on')
u = [-3.9 3.9];
plot(ax,u,b+m*(u-a),'--','Color',[0.84 0.26 0.04],'LineWidth',3)
plot(ax,a,b,'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'下方闭环的水平切线','x','y',xBox,yBox,-7:7,-4:4)
fprintf('P: %.4f %.4f   m = %.5f\n',a,b,m)
