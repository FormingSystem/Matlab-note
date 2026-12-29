%% 【01】 达到 8 V 的时刻与首次超过 8 V 的样本
fig = figure;
ax = axes(fig);
W = @(t) 12*(1-exp(-t)./(1+t));
t = 0:0.005:2;
s = 0:0.5:2;
v = W(s);
k = find(v>8,1);
j = k-1:k;
u = fzero(@(t) W(t)-8,s(j));
p = plot(ax,t,W(t),'-',[0 2],[8 8],'--',LineWidth=3.5);
colororder(ax,{'#1463A0','#B94A0C'})
hold(ax,'on')
d = plot(ax,s,v,'o',Color='#1463A0',MarkerFaceColor='#1463A0',MarkerSize=12);
e = plot(ax,u,W(u),'d',Color='#B94A0C',MarkerFaceColor='#B94A0C',MarkerSize=14);
b = plot(ax,s(k),v(k),'s',Color='#007965',LineWidth=3,MarkerSize=23);
hold(ax,'off')
style901(ax,'达到 8 V 的时刻与首次超过 8 V 的样本','t (s)','电压 (V)', ...
    [-0.15 2.16],[-1.4 12.5],0:0.5:2,0:2:12)
text(ax,u-0.025,8.55,sprintf('%.6f s',u),HorizontalAlignment='right',FontSize=21)
legend(ax,[p(1) d p(2) e b],{'连续模型','采样','门限','交点','首超样本'}, ...
    Position=[0.55 0.32 0.27 0.18],NumColumns=2,FontSize=21)
fprintf('%d  %.1f  %.6f  %d\n',[j;s(j);v(j);v(j)>8])
fprintf('%.6f  %.6f\n',u,W(u))

%% 【02】 矩形板的长、宽与对角线
fig = figure;
ax = axes(fig);
a = 8;
b = 6;
d = hypot(a,b);
plot(ax,1+[0 a a 0 0],1+[0 0 b b 0],'-', ...
    [1 1+a],[1 1+b],'--',LineWidth=3.5);
colororder(ax,{'#1463A0','#B94A0C'})
style901(ax,'矩形板的长、宽与对角线','x (cm)','y (cm)', ...
    [-1.2 11.2],[-0.9 8.3],[0 1 5 9],[0 1 7])
ax.DataAspectRatio = [1 1 1];
ax.Title.Position = [0.5 1.10 0];
text(ax,[5 9.85 4],[1.48 4 4.35],compose('%g cm',[a b d]), ...
    HorizontalAlignment='center',FontSize=23)
fprintf('%g  %g  %g  %g  %g\n',a,b,d,2*(a+b),a*b)

%% 【03】 两个距离之和小于 3
fig = figure;
ax = axes(fig);
f = @(x) abs(x-1)+abs(x-3);
x = -0.5:0.01:4.5;
q = [0.5 1 3 3.5];
p = plot(ax,x,f(x),'-',[-0.5 4.5],[3 3],'--',LineWidth=3.5);
colororder(ax,{'#1463A0','#B94A0C'})
hold(ax,'on')
plot(ax,[1 3],f([1 3]),'o',MarkerSize=12,Color='#1463A0',MarkerFaceColor='#1463A0')
plot(ax,[0.5 3.5],[3 3],'d',MarkerSize=14,Color='#B94A0C',MarkerFaceColor='#B94A0C')
d = plot(ax,[0.5 3.5],[0 0],'-o',Color='#007965',MarkerFaceColor='w',MarkerSize=15,LineWidth=4);
hold(ax,'off')
style901(ax,'两个距离之和小于 3 的解是开区间 (0.5, 3.5)','x','f(x)', ...
    [-0.76 4.85],[-0.65 5.6],[-0.5 0 0.5 1 2 3 3.5 4 4.5],0:5)
ax.YTickLabel = {};
text(ax,-0.6*ones(1,5),1:5,string(1:5),FontSize=20,Color=ax.YColor,HorizontalAlignment='right')
legend(ax,[p(1) p(2) d],{'两距离之和','水平线 y = 3','解集'},Location='north', ...
    Orientation='horizontal',FontSize=21)
fprintf('%.1f  %d  %d\n',[q;f(q);f(q)<3])

%% 【04】 初始阻值与每轮并联后的等效阻值
fig = figure;
ax = axes(fig);
F = @(r) 2*r./(2+r);
x = 0.01:0.01:6;
r0 = x;
r1 = F(r0);
r2 = F(r1);
r3 = F(r2);
p = plot(ax,x,r0,'-',x,r1,'--',x,r2,'-.',x,r3,':',LineWidth=3.5);
colororder(ax,{'#1463A0','#B94A0C','#007965','#753F97'})
% 空心圆只标出排除的端点，四组数据都从 0.01 kΩ 开始。
line(ax,0,0,LineStyle='none',Marker='o',Color='#16304A', ...
    MarkerFaceColor='w',MarkerSize=16,LineWidth=3,HandleVisibility='off')
style901(ax,'初始阻值 x > 0，每轮再并联一个 2 kΩ 电阻','x (kΩ)','等效阻值 (kΩ)', ...
    [-0.5 6.4],[-0.65 6.6],0:6,[0 0.5 1 1.5 2:6])
legend(ax,p,{'初始','第 1 轮','第 2 轮','第 3 轮'}, ...
    Position=[0.23 0.66 0.22 0.14],NumColumns=2,FontSize=21)
fprintf('%d  %.6f\n',[0:3;r0(end) r1(end) r2(end) r3(end)])

%% 【05】 在含边界的矩形内数整数点
fig = figure;
ax = axes(fig);
[X,Y] = meshgrid(-3:3,-2:2);
inside = max(abs(X),2*abs(Y))<=2;
fill(ax,[-2 2 2 -2],[-1 -1 1 1],[0 121 101]/255,FaceAlpha=0.1,EdgeColor='#007965',LineWidth=3)
hold(ax,'on')
plot(ax,X(inside),Y(inside),'o',Color='#1463A0',MarkerFaceColor='#1463A0',MarkerSize=13)
plot(ax,X(~inside),Y(~inside),'x',Color='#B94A0C',MarkerSize=15,LineWidth=3)
hold(ax,'off')
style901(ax,'实心点满足条件，叉号表示其余整数点','x','y', ...
    [-3.6 3.6],[-2.55 2.55],-3:3,-2:2)
ax.DataAspectRatio = [1 1 1];
ax.Title.Position = [0.5 1.10 0];
ax.XTickLabel = {'−3','','−1','','1','','3'};
ax.YTickLabel = {'−2','','','','2'};
text(ax,[-2.22 2.19],[-0.25 -0.25],{'−2','2'},FontSize=20, ...
    Color=ax.XColor,HorizontalAlignment='center')
text(ax,[-0.15 -0.15],[-1.2 1.2],{'−1','1'},FontSize=20, ...
    Color=ax.YColor,HorizontalAlignment='right')
fprintf('%d  %d  %d  %d\n',size(inside),nnz(inside),nnz(~inside))

%% 【06】 第几次更新后首次超过 7 V
fig = figure;
ax = axes(fig);
n = 0:6;
y = zeros(size(n));
for j = 1:numel(n)-1
    y(j+1) = (y(j)+8)/2;
end
k = find(y>7,1);
p = plot(ax,[0 6],[7 7],'--',[0 6],[8 8],':',LineWidth=3.5);
p(2).LineWidth = 2;
colororder(ax,{'#B94A0C','#475669'})
hold(ax,'on')
d = plot(ax,n,y,'o',Color='#1463A0',MarkerFaceColor='#1463A0',MarkerSize=9);
e = plot(ax,n(k),y(k),'s',Color='#007965',LineWidth=3,MarkerSize=21);
hold(ax,'off')
style901(ax,'第 3 次恰好达到 7 V，第 4 次首次超过','更新次数','电压 (V)', ...
    [-0.56 6.5],[-0.83 8.55],0:6,[0 2 4 6 7 8])
text(ax,n(end),7.48,sprintf('%.3f V',y(end)),FontSize=21,HorizontalAlignment='right')
legend(ax,[d p(1) p(2) e],{'离散电压','门限 7 V','上界 8 V','首次超过'}, ...
    Position=[0.52 0.36 0.29 0.13],NumColumns=2,FontSize=21)
fprintf('%d  %.3f  %d\n',[n;y;y>7])
