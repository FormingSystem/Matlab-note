%% 【01】 I37　上下两支和同一条切线
ax = axes(figure);
% 用正弦取样，在曲线左右两端加密。两端按定义取 y = 0。
x = unique([sqrt(2)*sin((-500:500)*pi/1000) -1 0 1]);
y = x.^2.*sqrt(max(0,2-x.^2));
y([1 end]) = 0;
plot(ax,x,y,x,-y,'LineWidth',3,'Color','#125D96')
hold(ax,'on')
u = [-1.4 1.4];
yP = y(x==1);
m = (8-6)/(2*yP);
plot(ax,u,yP+m*(u-1),'--','LineWidth',3,'Color','#BD440F')
plot(ax,[-1 1],[-1 1],'ko','MarkerFaceColor','k','MarkerSize',9)
text(ax,0.72,1.20,'P (1, 1)','FontSize',20)
text(ax,-0.97,-1.25,'(−1, −1)','FontSize',20)
style301(ax,'直线 y = x 在两处与曲线相切','x','y',[-1.6 1.6],[-1.55 1.55],-1.5:0.5:1.5,-1:0.5:1)
fprintf('I37   y(1) = %g   slope = %g\n',yP,m)

%% 【02】 I38　斜切线与两条水平切线
ax = axes(figure);
a = 8/3;
b = a*sqrt(4-a);
x = unique([-1.7:0.002:4 a 3 4]);
y = x.*sqrt(4-x);
plot(ax,x,y,x,-y,'LineWidth',3,'Color','#125D96')
hold(ax,'on')
u = [-1.7 4.3];
yP = -y(x==3);
m = (8*3-3*3^2)/(2*yP);
plot(ax,u,yP+m*(u-3),'--','Color','#BD440F','LineWidth',3)
plot(ax,u,[b b],'-.',u,[-b -b],'-.','Color','#13735B','LineWidth',2.5)
plot(ax,[a a],[b -b],'ko','MarkerFaceColor','k','MarkerSize',9)
plot(ax,3,-3,'kd','MarkerFaceColor','#F4B449','MarkerSize',11,'LineWidth',2)
text(ax,3.12,-3.8,'P (3, −3)','FontSize',20)
style301(ax,'菱形处的切线倾斜，两个黑点处的切线水平','x','y', ...
    [-1.7 4.5],[-5.6 4.6],-1:4,-5:4)
fprintf('I38   y(3) = %g   slope = %g   horizontal at x = %.6f, y = +/-%.6f\n', ...
    yP,m,a,b)

%% 【03】 I45　改变常数后水平切点的个数
fig = figure;
[X,Y] = meshgrid(-2.5:0.005:2.5,-2.8:0.005:2.8);
panels = [axes(fig) axes(fig)];
for j = 1:2
    ax = panels(j);
    k = 3*(j-1);
    F = Y.^4-5*Y.^2+4-(X.^3-3*X+k);
    contour(ax,X,Y,F,[0 0],'LineWidth',3,'LineColor','#125D96')
    hold(ax,'on')
    % 只保留 y² 为正的根，每个根给出两个点。
    a = [-1 1];
    D = sqrt(9+4*(a.^3-3*a+k));
    z = [(5+D)/2 (5-D)/2];
    u = [a a];
    u = u(z>0);
    v = sqrt(z(z>0));
    plot(ax,[u u],[v -v],'ko','MarkerFaceColor','k','MarkerSize',8)
    if k == 0
        t = [-1.5 1.5];
        plot(ax,t,1+t/2,'--',t,2-t/4,'--','Color','#BD440F','LineWidth',2.5)
        plot(ax,[0 0],[1 2],'kd','MarkerFaceColor','#F4B449','MarkerSize',10,'LineWidth',1.5)
        label = '原式与两条指定切线';
    else
        label = '右边加 3 后的曲线';
    end
    style301(ax,label,'x','y',[-2.5 2.5],[-2.8 2.8],-2:2,-2:2)
    ax.Layer = 'bottom';
    ax.Position = [0.066+(j-1)*0.5 0.12 0.36 0.73];
    fprintf('I45   k = %g   horizontal points = %d\n',k,2*numel(v))
end

%% 【04】 I46　水平切点和交叉点
ax = axes(figure);
% 根号内非负给出横坐标范围 [1-d, 1+d]，两端内外两支交会。
d = sqrt(1+2/sqrt(3));
x = unique([1+d*sin((-600:600)*pi/1200) 0 1 2]);
z = sqrt(max(0,4-3*x.^2.*(x-2).^2));
z([1 end]) = 0;
outer = sqrt(2+z);
inner = sqrt(2-z);
plot(ax,x,outer,x,-outer,x,inner,x,-inner,'LineWidth',3,'Color','#125D96')
hold(ax,'on')
u = [0 1 1 2];
v = [2 1 sqrt(3) 2];
plot(ax,[u u],[v -v],'ko','MarkerFaceColor','k','MarkerSize',9)
plot(ax,[0 2],[0 0],'kd','MarkerFaceColor','#F4B449','MarkerSize',11,'LineWidth',2)
style301(ax,'黑点处的切线水平，菱形处有两支相交','x','y', ...
    [-0.75 2.75],[-2.4 2.4],-0.5:0.5:2.5,-2:0.5:2)
fprintf('I46   horizontal points = %d   at x = 1: y = +/-%.6f, +/-%.6f\n', ...
    2*numel(u),inner(x==1),outer(x==1))

%% 【05】 I53　同心圆与过圆心的直线
fig = figure;
ax = axes(fig);
hold(ax,'on')
t = linspace(0,2*pi,1001);
for r = [1 2]
    plot(ax,1+r*cos(t),r*sin(t),'Color','#125D96','LineWidth',3)
end
u = [-2.5 2.5];
plot(ax,1+u,u,'--',[1 1],u,'--','Color','#BD440F','LineWidth',3)
P = [1+sqrt(2) sqrt(2)];
plot(ax,P(1),P(2),'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'同心圆与过圆心的直线','x','y',[-1.5 3.5],[-2.5 2.5],-1:3,-2:2)
ax.Position = [0.058 0.12 0.383 0.73];
ax.DataAspectRatio = [1 1 1];

% 在黑点处只画两条切线，方向分别与左图同色的曲线相切。
ax = axes(fig);
U = [-1 1];
V = [1 1];
e = U/norm(U);
f = V/norm(V);
A = P+[-1.8;1.8]*e;
B = P+[-1.8;1.8]*f;
C = P+0.24*[e; e+f; f];
plot(ax,A(:,1),A(:,2),'Color','#125D96','LineWidth',3)
hold(ax,'on')
plot(ax,B(:,1),B(:,2),'-','Color','#BD440F','LineWidth',3)
plot(ax,C(:,1),C(:,2),'k-','LineWidth',2)
plot(ax,P(1),P(2),'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'黑点处的两条切线','x','y',[-0.9 4.3],[-1.4 3.8],0:4,-1:3)
ax.Position = [0.558 0.12 0.383 0.73];
ax.DataAspectRatio = [1 1 1];
fprintf('I53   P = (%.6f, %.6f)   dot(U,V) = %g\n',P,dot(U,V))

%% 【06】 I54　共过一点的两族圆
fig = figure;
ax = axes(fig);
hold(ax,'on')
t = linspace(0,2*pi,1001);
for a = [2 4]
    plot(ax,1+a*(1+cos(t))/2,a*sin(t)/2,'Color','#125D96','LineWidth',3)
end
for b = [2 4]
    plot(ax,1+b*cos(t)/2,b*(1+sin(t))/2,'--','Color','#BD440F','LineWidth',3)
end
P = [2 1];
plot(ax,P(1),P(2),'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'共过一点的两族圆','x','y',[-1.5 5.5],[-2.3 4.7],-1:5,-2:4)
ax.Position = [0.058 0.12 0.383 0.73];
ax.DataAspectRatio = [1 1 1];

% 在黑点处只画两条切线，方向分别与左图同色的曲线相切。
ax = axes(fig);
U = [1 0];
V = [0 1];
e = U/norm(U);
f = V/norm(V);
A = P+[-1.8;1.8]*e;
B = P+[-1.8;1.8]*f;
C = P+0.24*[e; e+f; f];
plot(ax,A(:,1),A(:,2),'Color','#125D96','LineWidth',3)
hold(ax,'on')
plot(ax,B(:,1),B(:,2),'-','Color','#BD440F','LineWidth',3)
plot(ax,C(:,1),C(:,2),'k-','LineWidth',2)
plot(ax,P(1),P(2),'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'黑点处的两条切线','x','y',[-0.9 4.3],[-1.4 3.8],0:4,-1:3)
ax.Position = [0.558 0.12 0.383 0.73];
ax.DataAspectRatio = [1 1 1];
fprintf('I54   P = (%.6f, %.6f)   dot(U,V) = %g\n',P,dot(U,V))

%% 【07】 I55　抛物线与椭圆
fig = figure;
ax = axes(fig);
hold(ax,'on')
t = linspace(0,2*pi,1001);
u = -1.7:0.002:1.7;
plot(ax,1+u,u.^2,1+u,-u.^2,'Color','#125D96','LineWidth',3)
for k = [3 6]
    plot(ax,1+sqrt(k)*cos(t),sqrt(k/2)*sin(t),'--','Color','#BD440F','LineWidth',3)
end
P = [2 1];
plot(ax,P(1),P(2),'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'抛物线与椭圆','x','y',[-1.8 3.8],[-2.8 2.8],-1:3,-2:2)
ax.Position = [0.058 0.12 0.383 0.73];
ax.DataAspectRatio = [1 1 1];

% 在黑点处只画两条切线，方向分别与左图同色的曲线相切。
ax = axes(fig);
U = [1 2];
V = [-2 1];
e = U/norm(U);
f = V/norm(V);
A = P+[-1.8;1.8]*e;
B = P+[-1.8;1.8]*f;
C = P+0.24*[e; e+f; f];
plot(ax,A(:,1),A(:,2),'Color','#125D96','LineWidth',3)
hold(ax,'on')
plot(ax,B(:,1),B(:,2),'-','Color','#BD440F','LineWidth',3)
plot(ax,C(:,1),C(:,2),'k-','LineWidth',2)
plot(ax,P(1),P(2),'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'黑点处的两条切线','x','y',[-0.9 4.3],[-1.4 3.8],0:4,-1:3)
ax.Position = [0.558 0.12 0.383 0.73];
ax.DataAspectRatio = [1 1 1];
fprintf('I55   P = (%.6f, %.6f)   dot(U,V) = %g\n',P,dot(U,V))

%% 【08】 I56　四次曲线与椭圆
fig = figure;
ax = axes(fig);
hold(ax,'on')
t = linspace(0,2*pi,1001);
x = -1.4:0.002:1.4;
plot(ax,x,x.^4,x,-x.^4,'Color','#125D96','LineWidth',3)
for b = [5 10]
    plot(ax,sqrt(b)*cos(t),sqrt(b)*sin(t)/2,'--','Color','#BD440F','LineWidth',3)
end
P = [1 1];
plot(ax,P(1),P(2),'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'四次曲线与椭圆','x','y',[-3.6 3.6],[-3.6 3.6],-3:3,-3:3)
ax.Position = [0.058 0.12 0.383 0.73];
ax.DataAspectRatio = [1 1 1];

% 在黑点处只画两条切线，方向分别与左图同色的曲线相切。
ax = axes(fig);
U = [1 4];
V = [-4 1];
e = U/norm(U);
f = V/norm(V);
A = P+[-1.8;1.8]*e;
B = P+[-1.8;1.8]*f;
C = P+0.24*[e; e+f; f];
plot(ax,A(:,1),A(:,2),'Color','#125D96','LineWidth',3)
hold(ax,'on')
plot(ax,B(:,1),B(:,2),'-','Color','#BD440F','LineWidth',3)
plot(ax,C(:,1),C(:,2),'k-','LineWidth',2)
plot(ax,P(1),P(2),'ko','MarkerFaceColor','k','MarkerSize',10)
style301(ax,'黑点处的两条切线','x','y',[-0.9 4.3],[-1.4 3.8],0:4,-1:3)
ax.Position = [0.558 0.12 0.383 0.73];
ax.DataAspectRatio = [1 1 1];
fprintf('I56   P = (%.6f, %.6f)   dot(U,V) = %g\n',P,dot(U,V))

%% 【09】 I60　零等值线和参照等值线
ax = axes(figure);
x = -0.5:0.01:4.5;
y = -1.6:0.01:1.6;
[X,Y] = meshgrid(x,y);
F = (X-2).^2+(X-2).*Y+Y.^2+1;
C0 = contourc(x,y,F,[0 0]);
C2 = contour(ax,x,y,F,[2 2],'LineColor','#125D96','LineWidth',3);
hold(ax,'on')
plot(ax,2,0,'ko','MarkerFaceColor','k','MarkerSize',10)
text(ax,1.49,0.23,'F = 1','FontSize',21)
text(ax,3.20,-0.92,'F = 2','FontSize',21,'Color','#125D96')
style301(ax,'蓝线用作参照，F = 0 没有实点','x','y', ...
    [-0.5 4.5],[-1.6 1.6],0:4,-1.5:0.5:1.5)
ax.Layer = 'bottom';
ax.DataAspectRatio = [1 1 1];
fprintf('I60   min on grid = %g   isempty(C0) = %d   isempty(C2) = %d\n', ...
    min(F,[],'all'),isempty(C0),isempty(C2))

%% 【10】 I62　椭圆上另一处与法线相交的点
ax = axes(figure);
% 配方得到 3*x^2/4 + (y-x/2)^2 = 7。
t = linspace(0,2*pi,1201);
x = sqrt(28/3)*cos(t);
y = x/2+sqrt(7)*sin(t);
P = [1 3];
N = [-1 5];
Q = P-26/31*N;
L = P+[-1.25;0.18]*N;
T = P+[-0.52;0.52]*[5 1];
plot(ax,x,y,'Color','#125D96','LineWidth',3)
hold(ax,'on')
plot(ax,L(:,1),L(:,2),'--','Color','#BD440F','LineWidth',3)
plot(ax,T(:,1),T(:,2),'-.','Color','#13735B','LineWidth',2.5)
plot(ax,[P(1) Q(1)],[P(2) Q(2)],'ko','MarkerFaceColor','k','MarkerSize',10)
text(ax,1.27,3.55,'P (1, 3)','FontSize',20)
text(ax,2.20,-1.54,'Q','FontSize',20)
style301(ax,'过 P 的法线再次与椭圆相交于 Q','x','y',[-6 6],[-3.8 4.4],-5:5,-3:4)
ax.DataAspectRatio = [1 1 1];
legend(ax,{'椭圆','法线','切线'},'FontSize',19,'Location','northwest')
fprintf('I62   Q = (%.6f, %.6f)\n',Q)

%% 【11】 I67　光源、切点和阴影边界
ax = axes(figure);
t = linspace(0,2*pi,1201);
A = [-5 0];
T = [-16/5 6/5];
m = (T(2)-A(2))/(T(1)-A(1));
S = [1 m*(1-A(1))];
fill(ax,4*cos(t),2*sin(t),[0.87 0.94 1],'EdgeColor','#125D96','LineWidth',3)
hold(ax,'on')
plot(ax,[S(1) S(1)],[0 S(2)],'--','Color','#13735B','LineWidth',2.5)
plot(ax,[A(1) S(1)],[A(2) S(2)],'Color','#BD440F','LineWidth',3)
plot(ax,[A(1) T(1)],[A(2) T(2)],'ko','MarkerFaceColor','k','MarkerSize',10)
plot(ax,S(1),S(2),'kd','MarkerFaceColor','#F4B449','MarkerSize',14,'LineWidth',2)
text(ax,-5.76,-0.44,'A (−5, 0)','FontSize',20)
text(ax,-3.65,1.54,'T','FontSize',20)
text(ax,1.34,4.03,'光源 (1, 4)','FontSize',20)
text(ax,1.22,2.78,'h = 4','FontSize',21,'Color','#13735B')
style301(ax,'经过 A 的边界光线在 T 处与椭圆相切','x','y', ...
    [-6.1 5.7],[-2.5 4.8],-5:5,-2:4)
ax.DataAspectRatio = [1 1 1];
fprintf('I67   slope = %.6f   T = (%.6f, %.6f)   h = %g\n',m,T,S(2))
