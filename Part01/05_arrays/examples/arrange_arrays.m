%% 【01】同一对列向量的两种拼法
A = [11;21;31];
B = [12;22;32];
H = [A B]
V = [A;B]
% 试错：[A B(1:2)]
%% 【02】先对帧号，再并排
A = [21 1;24 2;28 3];
B = [28 9;24 8;21 7];
wrong = [A B(:,2)]
order = [3 2 1];
D = B(order,:);
paired = isequal(A(:,1),D(:,1))
out = zeros(0,3);
if paired
    out = [A D(:,2)];
end
out
%% 【03】分块边界和整行宽度
A = [1 2;3 4]; B = [5;6];
C = [7 8 9];
M = [A B; C]
H = horzcat(A,B);
same = isequal(vertcat(H,C),M)
% 试错：[A;C]
%% 【04】行、列和页
A = [11 12;21 22;31 32];
B = A + 100;
V = cat(1,A,B); H = cat(2,A,B);
X = zeros(3,2,2);
X(:,:,1) = A; X(:,:,2) = B;
Y = cat(3,A,B);
v = [size(V) 1]; h = [size(H) 1];
shapes = [v;h;size(Y)]
same = isequal(X,Y)
page2 = Y(:,:,2)
pair = [Y(2,1,1) Y(2,1,2)]
% 试错：cat(3,A,B(1:2,:))
%% 【05】空输入和末尾的单例维
A = [1 2];
B = cat(2,A,[])
C = cat(2,zeros(0,1),zeros(0,2));
emptySize = size(C)
pages = size(A,3)
D = cat(4,A,A+10);
dims = size(D)
last = D(1,2,1,2)
%% 【06】读一列与交换行列
A = [11 12 13;21 22 23];
part = A(:,2)
B = A.'
row = B(2,:)
same = isequal(B,transpose(A))
oldSize = size(A);
%% 【07】非实数的两个转置
A = [1+2i 3-4i];
B = A.';
C = A';
parts = [real(B) imag(B) imag(C)]
value = C(2)
same = isequal(C,ctranspose(A))
back = isequal(C',A)
%% 【08】只转一页与逐页转置
A = cat(3,[1 2 3],[4 5 6]);
B = A(:,:,2).'
dims = size(A)
% 试错：A.'
%% 【09】同为三行两列
A = [11 12 13;21 22 23];
B = reshape(A,3,2)
C = A.'
trace = [A(3) B(3,1) C(2,1)]
same = isequal(B(:),A(:))
back = reshape(B,size(A));
% 试错：reshape(A,4,2)
%% 【10】留出一个待推断的维度
A = 1:12;
B = reshape(A,2,[],2);
dims = size(B)
page2 = B(:,:,2)
target = [2 []]
% 试错：reshape(A,target)
% 试错：reshape(A,5,[])
%% 【11】按帧交织还是按通道分段
A = [11 12 21 22 31 32];
U = reshape(A,2,[]);
F = U.'
G = reshape(A,[],2)
a = reshape(F.',1,[]);
b = reshape(G,1,[]);
both = isequal(a,A) && isequal(b,A)
check = [F(2,1) G(2,1)]
%% 【12】把批次放到第一维
A = reshape(1:12,3,2,2);
p = [3 1 2];
B = permute(A,p);
dims = size(B)
page2 = B(:,:,2)
trace = [A(2,2,1) B(1,2,2)]
C = reshape(A,size(B));
other = C(1,2,2)
% 试错：permute(A,[3 1 1])
%% 【13】交换等长的两维
A = reshape(1:12,3,2,2);
B = permute(A,[1 3 2]);
sameSize = isequal(size(A),size(B))
check = [A(2,2,1) B(2,2,1) B(2,1,2)]
T = permute(A,[2 1 3]);
page1 = T(:,:,1)
%% 【14】如何撤销维度置换
A = reshape(1:12,3,2,2);
p = [3 1 2]; B = permute(A,p);
C = ipermute(B,p);
q = zeros(1,3);
q(p) = 1:3
D = permute(B,q);
E = permute(B,p);
dims = size(E)
checks = [isequal(C,A) isequal(D,A)]
% 试错：permute(A,[2 1])
%% 【15】R1 增加一帧
A = [2 8;3 9];
B = [4;7];
wrong = [A B]
right = [A;B.']
% 试错：[A;B]
%% 【16】R2 消失的负号
A = [2-3i 4+1i];
B = A'; C = A.';
test = [imag(B) imag(C)]
again = isequal(B',A)
ok = isequal(C(1),2-3i)
%% 【17】P1 每帧三路
A = [4 7 0 2 8 3 5];
n = numel(A);
m = n - mod(n,3);
T = reshape(A(1:m),3,[]).'
tail = A(m+1:end)
test = [2 8 3];
ok = size(T,1) >= 2;
check = ok && isequal(T(2,:),test)
%% 【18】P2 从两批记录查回一格
A = [3 7;4 8;5 9];
B = [6 1;2 0;8 3];
X = cat(3,A,B);
p = [2 3 1];
Y = permute(X,p);
dims = size(Y)
frame2 = Y(:,:,2)
point = Y(1,2,3)
restored = ipermute(Y,p);
ok = isequal(restored,X)
