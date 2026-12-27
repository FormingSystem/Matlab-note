% 例 5.1　每行一帧，甲、乙两列均以 mV 计。只替换下面的输入即可复验。
% SPDX-License-Identifier: Apache-2.0
F = [21;24;28;33];
A = [4 3;0 0;0 0;5 7];
W = [true;false;true;true];
G = [21;24;28;33];
E = [4;0;1.25;8];

% 先确认列数、各列向量的长度和帧序。配对失败时不做标定。
tol = 0.25;
rows = size(A,1);
shape = size(A,2) == 2 && all(size(F) == [rows 1]);
shape = shape && all(size(W) == [rows 1]);
shape = shape && all(size(G) == [rows 1]) && all(size(E) == [rows 1]);
paired = shape && all(G == F);
B = A;
bad = [];
pass = false;
if paired
    B(W,2) = A(W,2) + 1;
    x = B(:,2);
    ok = isfinite(x) & isfinite(E);
    bad = find(W & (~ok | (abs(x-E) > tol)));
    kept = all(B(:,1) == A(:,1)) && all(x(~W) == A(~W,2));
    pass = any(W) && isempty(bad) && kept;
end

% 不配对和无已写行都不能通过。bad 只列出已配对的乙通道失败行。
paired
B
bad
pass
