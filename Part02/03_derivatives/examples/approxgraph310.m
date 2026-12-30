%% 【01】 在零弧度附近和三弧度处比较近似
x = linspace(-3,3,1201);
f = cos(x);
L = ones(size(x));
P = 1-x.^2/2;
ax = axes(figure);
plot(ax,x,f,'-',x,L,'--',x,P,'-.','LineWidth',4)
hold(ax,'on')
plot(ax,[3 3],[P(end) L(end)],'k:','LineWidth',2)
plot(ax,[3 3 3],[f(end) L(end) P(end)], ...
    'ko','MarkerFaceColor','k','MarkerSize',10)
colororder(ax,{'#185A9D','#B63A10','#00725D'})
style301(ax,'在零弧度附近和 3 弧度处比较两种近似','x','y', ...
    [-3.5 3.5],[-4 2],-3:3,-4:1)
legend(ax,{'cos x','切线 L','抛物线 P'}, ...
    'Location','northeast','Orientation','horizontal','FontSize',19)
fprintf('x = 3: f = %.6f, L = %.1f, P = %.1f\n',f(end),L(end),P(end))

%% 【02】 抛物线与余弦误差带的交点
x = linspace(-1.7,1.7,681);
f = cos(x);
P = 1-x.^2/2;
r = fzero(@(t) cos(t)-0.1-(1-t^2/2),[1 1.5]);
z = [-r r];
h = 1-z.^2/2;
ax = axes(figure);
plot(ax,x,f+0.1,'-',x,f-0.1,'--',x,P,'-.','LineWidth',4)
hold(ax,'on')
plot(ax,[z;z],[0 0;h],'k:','LineWidth',2)
plot(ax,z,h,'kd','MarkerSize',14,'MarkerFaceColor','#FFBE33','LineWidth',2)
colororder(ax,{'#185A9D','#B63A10','#00725D'})
style301(ax,'抛物线从误差带的下边界穿出','x','y', ...
    [-1.9 1.9],[-0.6 1.55],[-1.7 -r -1 -0.5 0 0.5 1 r 1.7],-0.5:0.25:1.25)
legend(ax,{'cos x + 0.1','cos x − 0.1','抛物线 P'}, ...
    'Location','northeast','Orientation','horizontal','FontSize',19)
fprintf('x = %.8f %.8f\n',z)

%% 【03】 在非零中心比较两种平方根近似
x = linspace(-5,31,1801);
z = x-4;
f = sqrt(x+5);
L = 3+z/6;
P = L-z.^2/216;
ax = axes(figure);
plot(ax,x,f,'-',x,L,'--',x,P,'-.','LineWidth',4)
hold(ax,'on')
plot(ax,[31 31],[P(end) L(end)],'k:','LineWidth',2)
plot(ax,[-5 4 31 31 31],[0 3 f(end) L(end) P(end)], ...
    'ko','MarkerFaceColor','k','MarkerSize',10)
colororder(ax,{'#185A9D','#B63A10','#00725D'})
style301(ax,'在 x = 4 处作近似，在 x = 31 处检验','x','y', ...
    [-7 34],[-0.8 9.4],[-5 0 4 10 16 22 28 31],0:8)
legend(ax,{'平方根函数','切线 L','抛物线 P'}, ...
    'Location','northeast','Orientation','horizontal','FontSize',19)
fprintf('x = 31: f = %.3f, L = %.3f, P = %.3f\n',f(end),L(end),P(end))

%% 【04】 四个偶数阶泰勒多项式与余弦函数
x = linspace(-5,5,2001);
f = cos(x);
T2 = 1-x.^2/2;
T4 = T2+x.^4/factorial(4);
T6 = T4-x.^6/factorial(6);
T8 = T6+x.^8/factorial(8);
ax = axes(figure);
curves = plot(ax,x,f,'-',x,T2,'--',x,T4,'-.',x,T6,':',x,T8,'-','LineWidth',4);
curves(5).LineWidth = 2.5;
colororder(ax,{'#185A9D','#B63A10','#00725D','#7334A8','#BC2355'})
style301(ax,'在同一视窗中比较余弦函数和四个多项式','x','y', ...
    [-5 5],[-1.4 1.4],-5:5,(-3:3)*0.4)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,{'cos x','T_2','T_4','T_6','T_8'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('x = 5: %.6f %.6f %.6f %.6f %.6f\n', ...
    f(end),T2(end),T4(end),T6(end),T8(end))
