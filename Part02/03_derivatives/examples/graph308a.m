%% 【01】 Z05　相同的十年倍数
x = 0:0.1:40;
u = 20:0.1:40;
a = 100*1.2 .^ (x/10);
b = 150*1.2 .^ ((u-20)/10);
ax = axes(figure);
plot(ax,x,a,u,b,'--','LineWidth',3)
hold(ax,'on')
plot(ax,[0 10 20 30],[100 120 150 180],'ko','LineWidth',2,'MarkerSize',11)
plot(ax,40,204,'kd','MarkerSize',8,'MarkerFaceColor','k')
style301(ax,'两个模型的数量 P（千个）与时间 t（年）','t','P', ...
    [-2 44],[-15 242],0:5:40,0:30:210)
legend(ax,{'用第 0、10 年','用第 20、30 年','定参点','第 40 年记录'}, ...
    'Location','north','FontSize',19)
fprintf('at year 40 = %.2f %.2f\n',a(end),b(end))

%% 【02】 Z08　余量与水平线相交
t = 0:0.1:80;
m = 64*2.^(-t/18);
hit = 18*log2(64/10);
ax = axes(figure);
plot(ax,t,m,[0 80],[10 10],'--','LineWidth',3)
hold(ax,'on')
plot(ax,[hit hit],[0 10],':k','LineWidth',2)
plot(ax,hit,10,'ko','MarkerSize',12,'MarkerFaceColor','white','LineWidth',3)
text(ax,hit,14,sprintf('%.2f d',hit),'FontSize',20,'HorizontalAlignment','center')
style301(ax,'剩余质量 m（mg）与时间 t（天）','t','m', ...
    [-4 84],[-4 72],0:10:80,0:10:70)
legend(ax,{'剩余质量','10 mg'},'Location','northeast','FontSize',20)
fprintf('intersection = %.5f d\n',hit)
