%% 【01】 按位置找回温度
x = [0 3 7]; y = [0 5];
Z = [21 23 26; 25 28 32];
[X,Y] = meshgrid(x,y);
disp(size(Z))
disp([X(2,3) Y(2,3) Z(2,3)])

%% 【02】 由两个向量展开坐标
x = [2 4 6 8]; y = [4; 8; 16];
[X,Y] = meshgrid(x,y);
disp(size(X))
disp(X(2,:))
disp(Y(:,3).')
disp([X(2,3) Y(2,3)])

%% 【03】 一个向量兼作两轴
a = [0 2 5];
[X,Y] = meshgrid(a);
disp(size(X))
disp([X(2,3) Y(2,3)])
disp([X(3,2) Y(3,2)])

%% 【04】 三对输入和九种组合
x = [2 4 6]; y = [4 8 16];
pair = x.^2./y;
[X,Y] = meshgrid(x,y);
Z = X.^2./Y;
disp(pair)
disp(Z)

%% 【05】 把功率填入三行四列
x = [2 4 6 8]; y = [4 8 16];
[X,Y] = meshgrid(x,y);
Z = X.^2./Y;
disp(Z)
disp([X(2,3) Y(2,3) Z(2,3)])

%% 【06】 从网格线查回一个顶点
x = [2 4 6 8]; y = [4 8 16];
[X,Y] = meshgrid(x,y);
Z = X.^2./Y;
f = figure; ax = axes(f);
h = mesh(ax,X,Y,Z);
disp(h.Type)
disp(h.EdgeColor)
disp([h.XData(2,3) h.YData(2,3) h.ZData(2,3)])

%% 【07】 同一张表改画曲面
x = [2 4 6 8]; y = [4 8 16];
[X,Y] = meshgrid(x,y);
Z = X.^2./Y;
f = figure; ax = axes(f);
h = surf(ax,X,Y,Z);
disp(h.Type)
disp(h.FaceColor)
disp([h.XData(2,3) h.YData(2,3) h.ZData(2,3)])

%% 【08】 用向量给出两轴坐标
x = [2 4 6 8]; y = [4 8 16];
[X,Y] = meshgrid(x,y);
Z = X.^2./Y;
f = figure; ax = axes(f);
h = surf(ax,x,y,Z);
disp(size(h.XData))
disp(size(h.YData))
disp(size(h.ZData))
disp([h.XData(3) h.YData(2) h.ZData(2,3)])

%% 【09】 省略坐标时使用序号
x = [2 4 6 8]; y = [4 8 16];
[X,Y] = meshgrid(x,y);
Z = X.^2./Y;
f = figure; ax = axes(f);
h = surf(ax,Z);
disp(h.XData)
disp(h.YData(:).')
disp([h.XData(3) h.YData(2) h.ZData(2,3)])

%% 【10】 自动选择等高线
x = [2 4 6 8]; y = [4 8 16];
[X,Y] = meshgrid(x,y);
Z = X.^2./Y;
f = figure; ax = axes(f);
[M,h] = contour(ax,X,Y,Z);
disp(numel(h.LevelList))
disp([min(h.LevelList) max(h.LevelList)])

%% 【11】 让程序选两个高度
x = [2 4 6 8]; y = [4 8 16];
[X,Y] = meshgrid(x,y);
Z = X.^2./Y;
f = figure; ax = axes(f);
[M,h] = contour(ax,x,y,Z,2);
disp(h.LevelList)
disp(size(M))

%% 【12】 明确指定三个高度
x = [2 4 6 8]; y = [4 8 16];
[X,Y] = meshgrid(x,y);
Z = X.^2./Y;
f = figure; ax = axes(f);
[M,h] = contour(ax,x,y,Z,[2 4 6]);
disp(h.LevelList)
disp([Z(1,2) Z(3,4)])

%% 【13】 只画四瓦并核对交点
x = [2 4 6 8]; y = [4 8 16];
[X,Y] = meshgrid(x,y);
Z = X.^2./Y;
f = figure; ax = axes(f);
[M,h] = contour(ax,x,y,Z,[4 4]);
u = M(1,2:end); v = M(2,2:end);
u = u(v == 8);
disp(M(:,1))
disp([u u.^2/8])

%% 【14】 一个高度有几段线
x = [0 3 6 9]; y = [0 3 6];
Z = [0 0 0 6; 0 6 0 6; 0 0 0 6];
f = figure; ax = axes(f);
M = contour(ax,x,y,Z,[2 2]); k = 1;
while k <= size(M,2)
    n = M(2,k); u = M(1,k+1:k+n);
    disp([k M(1,k) n min(u) max(u)])
    k = k+n+1;
end

%% 【15】 指定的高度没有交线
x = [2 4 6 8]; y = [4 8 16];
[X,Y] = meshgrid(x,y);
Z = X.^2./Y;
f = figure; ax = axes(f);
[M,h] = contour(ax,x,y,Z,[20 20]);
disp(max(Z(:)))
disp(h.LevelList)
disp(isempty(M))

%% 【16】 等高线的坐标也会变
x = [2 4 6 8]; y = [4 8 16];
[X,Y] = meshgrid(x,y);
Z = X.^2./Y;
f = figure; ax = axes(f);
M = contour(ax,Z,[4 4]);
u = M(1,2:end);
disp([min(u) max(u)])
disp([Z(1,2) Z(3,4)])

%% 【17】 把按电压分行的表转正
x = [2 4 6]; y = [4 8 16];
A = [1 0.5 0.25; 4 2 1; 9 4.5 2.25];
Z = A.';
f = figure; ax = axes(f);
h = surf(ax,x,y,Z);
disp(size(A))
disp(size(Z))
disp([A(2,3) h.ZData(2,3) x(3)^2/y(2)])

%% 【18】 同一电荷量的两组输入
x = [1 2 4 6]; y = [1 2 3];
[X,Y] = meshgrid(x,y);
Z = X.*Y;
f = figure; ax = axes(f);
[M,h] = contour(ax,x,y,Z,[6 6]);
disp(size(Z))
disp(h.LevelList)
disp([Z(1,4) Z(3,2)])
disp(isempty(M))
