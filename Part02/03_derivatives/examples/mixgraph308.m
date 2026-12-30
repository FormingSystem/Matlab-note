%% 【01】 流速不同，终点相同
t = 0:0.02:4;
S = @(u) min(u,2)+0.25*max(u-2,0);
R = @(v) 2.25*exp(-v/5);
ax = axes(figure);
plot(ax,t,R(0.625*t),'b-',t,R(S(t)),'r--', ...
    2,R(0.625*2),'bo',2,R(S(2)),'rs', ...
    4,R(2.5),'kd','LineWidth',3,'MarkerSize',12)
style301(ax,'流出总量相同，第 2 小时末的余量却不同','t (h)','R (L)', ...
    [-0.3 4.45],[-0.18 2.6],0:0.5:4,0:0.25:2.5)
legend(ax,{'匀速','先快后慢','匀速第 2 小时末', ...
    '先快后慢第 2 小时末','共同终点'},'Location','northeast','FontSize',19)
fprintf('2 h: %.6f and %.6f L\n',R(0.625*2),R(S(2)))
fprintf('4 h: %.6f and %.6f L\n',R(0.625*4),R(S(4)))

%% 【02】 从比例下限反查预留量
x = 0:0.02:5;
h = @(u) 0.45*(1-u/5)*exp(-2.5/5);
b = 5*(1-0.25/h(0));
ax = axes(figure);
plot(ax,x,100*h(x),'b-',[0 5],[25 25],'r--', ...
    [b b],[0 25],'k:',[0 b],100*h([0 b]),'m-', ...
    b,100*h(b),'ko', ...
    'LineWidth',3,'MarkerSize',12)
style301(ax,'预留混合液越多，槽内末比例越低','x (L)','h (%)', ...
    [-0.4 5.5],[-2 31],0:0.5:5,0:5:30)
legend(ax,{'槽内末比例','比例下限','投影线','满足下限的线段','交点'}, ...
    'Location','east','FontSize',19)
text(ax,b+0.09,4,sprintf('x ≈ %.6f L',b),'FontSize',20, ...
    'BackgroundColor','white')
fprintf('x = %.9f L   h = %.6f %%\n',b,100*h(b))

%% 【03】 把预留部分计入总量
t = 0:0.02:4;
x = 5*(1-0.25/(0.45*exp(-2.5/5)));
saved = 0.45*x;
R = @(u) 2.25*exp(-0.625*u/5);
tank = @(u) (2.25-saved)*exp(-0.625*u/5);
total = @(u) tank(u)+saved;
ax = axes(figure);
plot(ax,t,R(t),'b-',t,total(t),'r-',t,tank(t),'k--', ...
    4,R(4),'bo',4,total(4),'rs',4,tank(4),'kd', ...
    'LineWidth',3,'MarkerSize',10)
style301(ax,'预留部分始终计入剩余总量','t (h)','体积 (L)', ...
    [-0.3 4.45],[-0.18 2.6],0:0.5:4,0:0.25:2.5)
legend(ax,{'不预留时的总量','按上限预留时的总量','按上限预留时的槽内量'}, ...
    'Location','northeast','FontSize',19,'AutoUpdate','off')
fprintf('4 h: %.6f %.6f %.6f L\n',R(4),total(4),tank(4))
fprintf('difference = %.6f L\n',total(4)-R(4))
