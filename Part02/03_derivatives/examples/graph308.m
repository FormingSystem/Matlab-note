%% 【01】 两点定参和留出检验
t = 0:0.05:12;
k = log(300/200)/4;
p = @(h) 200*exp(k*(h-3));
ax = axes(figure);
plot(ax,t,p(t),[3 7],[200 300],'o',11,414,'s', ...
    11,p(11),'d','LineWidth',3,'MarkerSize',12)
style301(ax,'用第 3、7 小时的数量预测第 11 小时','t','P', ...
    [-1 13],[-40 560],0:12,0:50:500)
legend(ax,{'指数模型','定参点','检验读数','预测值'}, ...
    'Location','north','FontSize',20)
fprintf('predicted = %.1f   observed = 414\n',p(11))

%% 【02】 剩余质量和门限
t = 0:0.1:24;
m = @(h) 80*2.^(-h/6);
ax = axes(figure);
plot(ax,t,m(t),[0 24],[20 20],'--',12,m(12),'o', ...
    15,m(15),'s','LineWidth',3,'MarkerSize',12)
style301(ax,'每 3 小时采一次，首次低于 20 毫克是哪一次','t','m', ...
    [-2 26],[-7 92],0:3:24,0:10:80)
legend(ax,{'剩余质量','20 毫克','恰好达到','首次低于'}, ...
    'Location','northeast','FontSize',20)
fprintf('12 h = %.3f mg   15 h = %.3f mg\n',m(12),m(15))

%% 【03】 从两侧接近同一室温
t = 0:0.25:60;
d = 2.^(-t/10);
ax = axes(figure);
plot(ax,t,20+60*d,t,20-12*d,[0 60],[20 20],'--', ...
    [0 10],[80 50],'o','LineWidth',3,'MarkerSize',12)
style301(ax,'每十分钟，温差缩小为原来的一半','t','T', ...
    [-5 65],[-8 92],0:10:60,0:10:80)
legend(ax,{'降温','升温','室温','定参读数'}, ...
    'Location','northeast','FontSize',20)
fprintf('60 min: hot = %.4f C   cold = %.4f C\n', ...
    20+60*d(end),20-12*d(end))
