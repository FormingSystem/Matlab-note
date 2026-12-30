%% 【01】 V29　总量与增长速度
t = 0:2:12;
y = [20 24 27 34 41 54 70];
[p,~,mu] = polyfit(t,y,3);
x = 0:0.025:12;
z = (x-mu(1))/mu(2);
C = polyval(p,z);
E = 20*1.1.^x;
d = polyval(polyder(p),z)/mu(2);
r = diff(y)./diff(t);
v = (r(1:end-1)+r(2:end))/2;
fig = figure;
ax = axes(fig);
plot(ax,x,C,'LineWidth',3,'Color','#125D96')
hold(ax,'on')
plot(ax,x,E,'--','LineWidth',3,'Color','#BC450F')
plot(ax,t,y,'ko','MarkerFaceColor','k','MarkerSize',8)
plot(ax,9,47,'kd','MarkerFaceColor','#FFBE33','MarkerSize',12)
style301(ax,'接入户数（千户）','t','P',[-1 13],[-4 84],0:2:12,0:20:80)
ax.Position = [0.071 0.11 0.36 0.72];
leg = legend(ax,{'三次','指数','拟合点','留出点'},'Location','northwest','FontSize',17);
leg.Position(1) = ax.Position(1)+0.05;
ax = axes(fig);
plot(ax,x,d,'LineWidth',3,'Color','#125D96')
hold(ax,'on')
plot(ax,x,E*log(1.1),'--','LineWidth',3,'Color','#BC450F')
plot(ax,t(2:end-1),v,'ko','MarkerFaceColor','k','MarkerSize',8)
style301(ax,'年增长速度（千户/年）','t','P''',[-1 13],[-0.5 12],0:2:12,0:2:10)
ax.Position = [0.571 0.11 0.36 0.72];
leg = legend(ax,{'三次式求导','指数式求导','两段均值'},'Location','northwest','FontSize',17);
leg.Position(1) = ax.Position(1)+0.05;
fprintf('V29   t = 9   cubic = %.4f   exp = %.4f\n',C(x==9),E(x==9))

%% 【02】 V30　记录与四次拟合
t = 0:2:12;
y = [12 15 14 18 19 24 27];
[p,~,mu] = polyfit(t,y,4);
x = 0:0.025:12;
z = (x-mu(1))/mu(2);
m = polyval(p,z);
d = polyval(polyder(p),z)/mu(2);
q = (y(3:end)-y(1:end-2))./(t(3:end)-t(1:end-2));
fig = figure;
ax = axes(fig);
plot(ax,x,m,'LineWidth',3,'Color','#125D96')
hold(ax,'on')
plot(ax,t,y,'ko','MarkerFaceColor','#FFBE33','MarkerSize',10)
style301(ax,'时延（毫秒）','t','A',[-1 13],[-2 34],0:2:12,0:5:30)
ax.Position = [0.071 0.11 0.36 0.72];
leg = legend(ax,{'四次拟合','原记录'},'Location','northwest','FontSize',17);
leg.Position(1) = ax.Position(1)+0.05;
ax = axes(fig);
plot(ax,x,d,'LineWidth',3,'Color','#BD440F')
hold(ax,'on')
plot(ax,t(2:end-1),q,'ko','MarkerFaceColor','#FFBE33','MarkerSize',10)
style301(ax,'时延变化率（毫秒/天）','t','A''',[-1 13],[-0.25 4],0:2:12,0:1:3)
ax.Position = [0.571 0.11 0.36 0.72];
legend(ax,{'模型导数','跨段差商'},'Location','northeast','FontSize',17)
fprintf('V30   t = 6   model = %.4f   secant = %.4f\n',d(x==6),q(3))

%% 【03】 V36　响应与灵敏度
x = (0:0.001:2).^2;
R = 8+32./(1+sqrt(x));
u = x(x>=0.01 & x<=0.25);
S = -16./(sqrt(u).*(1+sqrt(u)).^2);
fig = figure;
ax = axes(fig);
plot(ax,x,R,'LineWidth',3,'Color','#125D96')
hold(ax,'on')
plot(ax,[0 1],[40 24],'ko','MarkerSize',10,'MarkerFaceColor','#F8B32D')
style301(ax,'响应（毫伏）','x','R',[-0.3 4.4],[-3 46],0:4,0:10:40)
ax.Position = [0.071 0.11 0.36 0.72];
ax = axes(fig);
plot(ax,u,S,'LineWidth',3,'Color','#BD440F')
hold(ax,'on')
plot(ax,u([1 end]),S([1 end]),'ko','MarkerSize',10,'MarkerFaceColor','#F8B32D')
style301(ax,'低输入灵敏度（毫伏/单位）','x','S', ...
    [-0.02 0.27],[-150 12],0:0.05:0.25,-120:30:0)
ax.Position = [0.571 0.11 0.36 0.72];
fprintf('V36   first x = %.2f   slope = %.3f\n',u(1),S(1))
