%% 【01】 用一条切线估计多个根式值
fig = figure;
ax = axes(fig);
x = linspace(-5,15,801);
y = sqrt(x+5);
L = 3+(x-4)/6;
plot(ax,x,y,'-',x,L,'--','LineWidth',4)
hold(ax,'on')
plot(ax,4,3,'ko','MarkerSize',11,'MarkerFaceColor','k')
colororder(ax,{'#185A9D','#B63A10'})
style301(ax,'在 x = 4 处用切线近似平方根','x','y', ...
    [-6 17],[-0.5 6.6],[-5 0 4 8 12 15],0:6)
legend(ax,{'原函数','线性化','切点 (4, 3)'}, ...
    'Location','northeast','Orientation','horizontal','FontSize',19)
fprintf('at x = 4: f = %g, L = %g\n',y(x==4),L(x==4))

%% 【02】 哪一段切线落在误差带内
fig = figure;
ax = axes(fig);
x = linspace(-5,19,1201);
y = sqrt(x+5);
b = 0.375;
L = 3+(x-4)/6;
z = (3+[-1 1]*sqrt(6*b)).^2-5;
plot(ax,x,y+b,'-',x,y-b,':',x,L,'--','LineWidth',4)
hold(ax,'on')
plot(ax,z,sqrt(z+5)+b,'ko','MarkerSize',12, ...
    'MarkerFaceColor','w','LineWidth',3)
colororder(ax,{'#185A9D','#00725D','#B63A10'})
style301(ax,'把原曲线上下各平移 0.375','x','y', ...
    [-6 21],[-0.8 7.2],[-5 0 4 8 12 16 19],0:7)
legend(ax,{'上边界','下边界','切线','等号位置'}, ...
    'Location','northeast','Orientation','horizontal','FontSize',19)
fprintf('bounds %.5f %.5f\n',z)

%% 【03】 两条水平线给出两种误差限
fig = figure;
ax = axes(fig);
x = linspace(-3.75,18,871);
e = (sqrt(x+5)-3).^2/6;
b = [0.375 0.09375];
h = x-4;
plot(ax,h,e,'-',h,b(1)+0*h,'--',h,b(2)+0*h,':','LineWidth',4)
hold(ax,'on')
for k = 1:2
    z = (3+[-1 1]*sqrt(6*b(k))).^2-5;
    plot(ax,z-4,[1 1]*b(k),'ko','MarkerSize',11, ...
        'LineWidth',3,'MarkerFaceColor','w')
    fprintf('limit %.5f: x = %.5f %.5f\n',b(k),z)
end
colororder(ax,{'#185A9D','#B63A10','#00725D'})
style301(ax,'用离基点的偏移量 h = x − 4 读误差','h','E', ...
    [-9 16],[-0.08 0.72],[-7 -4 0 4 8 12 14],[0 0.09375 0.2 0.375 0.5 0.6])
legend(ax,{'绝对误差','限值 0.375','限值 0.09375'}, ...
    'Location','northeast','Orientation','horizontal','FontSize',19)

%% 【04】 从同一水平线读出两个变化量
fig = figure;
ax = axes(fig);
x = linspace(0,1.6,401);
y = x.^3-x+1;
L = 1+2*(x-1);
plot(ax,x,y,'-',x,L,'--','LineWidth',4)
hold(ax,'on')
plot(ax,[1 1.5],[1 1],'k:','LineWidth',3)
plot(ax,[1.5 1.5],[1 2.875],'-o','LineWidth',3,'MarkerSize',9)
plot(ax,[1.5 1.85],[2 1;2 1],'k:','LineWidth',2)
plot(ax,[1.85 1.85],[1 2],'-s','LineWidth',4,'MarkerSize',9)
plot(ax,[1 1.5],[1 2],'ko','MarkerSize',9,'MarkerFaceColor','k')
text(ax,1.12,0.8,'dx = 0.5','FontSize',19)
text(ax,1.56,2.52,'\Delta y = 1.875','FontSize',20)
text(ax,1.9,1.5,'dy = 1','FontSize',20)
colororder(ax,{'#185A9D','#B63A10','#00725D','#7334A8'})
style301(ax,'同一个横向增量，曲线和切线上升了多少','x','y', ...
    [-0.2 2.4],[-1.2 4.0],0:0.5:2,-1:3)
legend(ax,{'三次曲线','基点处的切线'}, ...
    'Location','northeast','Orientation','horizontal','FontSize',19)
fprintf('dx %.3f dy %.3f delta %.3f\n',0.5,L(x==1.5)-1,y(x==1.5)-1)
