%% 【01】 半差给出双曲正弦
x = -2:0.005:2;
p = exp(x)/2;
q = -exp(-x)/2;
y = p+q;
ax = axes(figure);
lines = plot(ax,x,p,'--',x,q,'-.',x,y,'-','LineWidth',4);
colororder(ax,{'#185A9D','#B63A10','#00725D'})
style301(ax,'半差给出双曲正弦','x','y', ...
    [-2.2 2.2],[-4 4],-2:0.5:2,-4:4)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'e^x / 2','-e^{-x} / 2','sinh x'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('sinh(0): %.6f\n',y(401))

%% 【02】 半和给出双曲余弦
x = -2:0.005:2;
p = exp(x)/2;
q = exp(-x)/2;
y = p+q;
ax = axes(figure);
lines = plot(ax,x,p,'--',x,q,'-.',x,y,'-','LineWidth',4);
colororder(ax,{'#185A9D','#B63A10','#00725D'})
style301(ax,'半和给出双曲余弦','x','y', ...
    [-2.2 2.2],[-0.4 4],-2:0.5:2,0:4)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'e^x / 2','e^{-x} / 2','cosh x'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('cosh(0): %.6f\n',y(401))

%% 【03】 双曲正切与两条水平渐近线
x = -4:0.01:4;
y = tanh(x);
u = ones(size(x));
ax = axes(figure);
lines = plot(ax,x,y,'-',x,u,'--',x,-u,'--','LineWidth',4);
colororder(ax,{'#185A9D','#B63A10','#00725D'})
style301(ax,'双曲正切与两条水平渐近线','x','y', ...
    [-4.3 4.3],[-1.3 1.3],-4:4,-1:0.5:1)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'tanh x','y = 1','y = -1'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('tanh(4): %.6f\n',y(end))

%% 【04】 同一条双曲线的两支
t = -1.5:0.005:1.5;
x = cosh(t);
y = sinh(t);
ax = axes(figure);
lines = plot(ax,x,y,'-',-x,y,'--','LineWidth',4);
colororder(ax,{'#185A9D','#B63A10','#00725D'})
style301(ax,'同一条双曲线的两支','x','y', ...
    [-3 3],[-2.4 2.4],-3:3,-2:2)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'右支 (cosh t, sinh t)','左支 (-cosh t, sinh t)'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('x at t = 0: %.6f\n',x(301))

%% 【05】 反函数的起点与两条开边界
x = -3:0.005:3;
u = 1:0.005:3;
v = -0.995:0.005:0.995;
ax = axes(figure);
lines = plot(ax,x,asinh(x),'-',u,acosh(u),'-.', ...
    v,atanh(v),'--','LineWidth',4);
colororder(ax,{'#185A9D','#B63A10','#00725D'})
hold(ax,'on')
plot(ax,1,0,'o','MarkerFaceColor','#B63A10','Color','#B63A10','MarkerSize',10)
plot(ax,[-1 -1 NaN 1 1],[-3.2 3.2 NaN 0.12 3.2],':k','LineWidth',2)
plot(ax,[1 1],[-3.2 -0.12],':k','LineWidth',2)
style301(ax,'反函数的起点与两条开边界','x','y', ...
    [-3.2 3.2],[-3.2 3.2],-3:3,-3:3)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'asinh x','acosh x','atanh x'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('acosh(1): %.6f\n',acosh(u(1)))

%% 【06】 内层正弦达到正负一时分段
x = linspace(-pi/2,pi/2,1201);
v = sin(2*x);
ok = abs(v)<1;
y = NaN(size(x));
y(ok) = atanh(v(ok));
ax = axes(figure);
lines = plot(ax,x,y,'-','LineWidth',4);
colororder(ax,{'#185A9D','#B63A10','#00725D'})
xline(ax,[-pi/4 pi/4],':k','LineWidth',2)
style301(ax,'内层正弦达到正负一时分段','x','y', ...
    [-1.7 1.7],[-3.6 3.6],-1.5:0.5:1.5,-3:3)
ax.Position([2 4]) = [0.16 0.69];
key = legend(ax,lines,{'atanh(sin(2x))'}, ...
    'Units','normalized','Orientation','horizontal','FontSize',19);
key.Position(1:2) = [0.5-key.Position(3)/2 0.025];
fprintf('breaks: %.6f\n',nnz(~ok))
