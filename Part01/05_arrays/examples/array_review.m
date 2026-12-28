%% 【01】R1 同一格写两次
v = zeros(1,4,'uint16');
W = false(1,4);
k = [4 2 4];
v(k) = [6 3 0]
W(k) = true;
counts = [numel(k) sum(W) sum(v~=0)]
kind = class(v)
%% 【02】R2 两行和两列
A = [8 2 4;5 1 7];
r = [2 1]; c = [1 3];
block = A(r,c)
k = sub2ind(size(A),r,c)
pair = A(k)
%% 【03】R3 同样的尺寸
A = reshape(1:12,2,3,2);
B = permute(A,[2 1 3]);
C = reshape(A,3,2,2);
pageB = B(:,:,2)
pageC = C(:,:,2)
sample = [B(2,1,2) C(2,1,2)]
%% 【04】R4 解方程还是逐项相除
A = [2 1;1 3]; b = [5;5];
x = A\b
check = A*x
each = A.\b
%% 【05】R5 哪一批没有读数
S = struct('v',{[3 8],[],6});
C = {S.v};
v = [S.v]
shape = size(C)
middle = isempty(C{2})
last = C{3}
%% 【06】D1 写过的零
A = [4;0;0];
W = [true;true;false];
wrong = A(A ~= 0)
v = A(W)
avg = mean(v)
%% 【07】D2 两种乘法
A = [2 3;4 5];
G = [1 0;0 2];
wrong = A.*G
right = A*G
g = [1 2];
scaled = A.*g
%% 【08】D3 只剩一帧
A = [4 8;6 2;2 5];
W = [false;true;false];
B = A(W,:);
wrong = mean(B)
avg = mean(B,1)
shape = size(avg)
%% 【09】P1 从交错码到帧表
v = [12 20 10 NaN 14 22 12 22];
r = [1 3 4 5];
A = 99*ones(5,2);
W = false(5,1);
A(r,:) = reshape(v,2,[]).';
W(r) = true;
disp(A)
disp(W)
%% 【10】P2 有效格的标定
A = [12 20;99 99;10 NaN;14 22;12 22];
W = [true;false;true;true;true];
z = [12 20]; g = [2 0.5];
good = W & isfinite(A);
Y = (A-z).*g;
Y(~good) = NaN
%% 【11】P3 交换报告顺序
Y = [0 0;NaN NaN;-4 NaN;4 1;0 1];
H = [31 7]; p = [2 1];
n = sum(isfinite(Y),1);
m = mean(Y,1,'omitmissing');
report = [H(p);n(p);m(p)]
%% 【12】P4 按编号查峰帧
A = [12 20;99 99;10 NaN;14 22;12 22];
F = [41;66;18;52;13]; H = [31 7];
W = logical([1;0;1;1;1]); id = 7;
z = [12 20]; g = [2 0.5]; p = [2 1];
B = A(:,p); j = find(H(p)==id);
k = p(j); out = zeros(0,3);
r = find(W & isfinite(B(:,j)));
if ~isempty(r)
    y = (B(r,j)-z(k))*g(k);
    hit = y==max(y);
    out = [r(hit) F(r(hit)) y(hit)];
end
disp(out)
