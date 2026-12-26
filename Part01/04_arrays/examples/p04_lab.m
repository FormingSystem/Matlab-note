% 第 4 章　对照一次下标读写、一个交错包和一次峰值查询。
% 基础 MATLAB R2026b。输入为教学构造数据。
% SPDX-License-Identifier: Apache-2.0

% 先读第四行，再在相同位置写入一个数。记录预期的读取错误。
A = [1 2;3 4;5 6];
readError = '';
try
    sample = A(4,2);
catch problem
    readError = problem.identifier;
end
assert(strcmp(readError,'MATLAB:badsubscript'))
fprintf('read: %s\n',readError)
A(4,2) = 9;
last = A(end,:);
[peak,idx] = max(A(:,2));
assert(isequal(last,[0 9]) && peak == 9 && idx == 4)
fprintf('growth: last=%s, peak=%g, index=%d\n',mat2str(last),peak,idx)

% 用原始帧号确认动态增删的结果。
D = [1 2;3 4;5 6];
B = [(1:3).' D];
B(2,:) = [2 3 8];
B(end+1,:) = [4 7 9];
B(2,:) = [];
assert(isequal(B,[1 1 2;3 5 6;4 7 9]))
fprintf('edited: %s\n',mat2str(B))

% 记录按秒、码交错传输。-1 为唯一故障标记。
raw = [0 1 1 3 2 -1 3 5 5 7];
D = reshape(raw,2,[]).';
ok = D(:,2) ~= -1;
validRows = [find(ok) D(ok,:)];
assert(isequal(reshape(D.',1,[]),raw))
assert(isequal(validRows(3,:),[4 3 5]) && isequal(raw(7:8),[3 5]))
[peak,idx] = max(validRows(:,3));
assert(isequal(validRows(idx,:),[5 5 7]))
fprintf('source: frame=%d, time=%g s, code=%g\n',validRows(idx,1),validRows(idx,2),peak)
packetError = '';
try
    incomplete = reshape(raw(1:9),2,[]);
catch problem
    packetError = problem.identifier;
end
assert(~isempty(packetError))
fprintf('incomplete: %s\n',packetError)

% 两个时刻、两个通道，比较按行修正和按列修正。
U = [1 0;2 1];
bias = [3;2];
corrected = U + bias
assert(isequal(corrected,[4 3;4 3]))
columnCorrected = U + [3 2]
assert(isequal(columnCorrected,[4 2;5 3]))
shapeError = '';
try
    incompatible = U + [3;2;1];
catch problem
    shapeError = problem.identifier;
end
assert(strcmp(shapeError,'MATLAB:sizeDimensionsMustMatch'))
fprintf('incompatible: %s\n',shapeError)
w = [0.25;0.75];
parts = U .* w.';
combined = U * w;
assert(isequal(sum(parts,2),combined,[0.25;1.25]))
assert(~isequal(U .* w,parts))
fprintf('weighted: parts=%s, total=%s mV\n',mat2str(parts),mat2str(combined))

% 峰值下标和秒数不必相等。
t = [0 0.5 2];
v = [2 7 6];
[peak,idx] = max(v);
assert(peak == 7 && idx == 2 && t(idx) == 0.5)
fprintf('sample: peak=%g mV, index=%d, time=%g s\n',peak,idx,t(idx))
v(3) = 7;
[peak,idx] = max(v);
assert(idx == 2 && isequal(t(v==peak),[0.5 2]))
fprintf('tie: first=%d, times=%s s\n',idx,mat2str(t(v==peak)))

% 章末练习。分组而非交错的缓存，按相同次序比较两列读数。
buf = [0 1 4 8 0 -1 7 7];
D = reshape(buf,[],2);
ok = D(:,2) ~= -1;
id = find(ok);
rows = D(ok,:);
hit = rows(:,2) == max(rows(:,2));
answer = [id(hit) rows(hit,1)];
observed = [3;6;7];
predicted = [3 5 7];
allPairs = observed - predicted;
delta = observed - predicted.';
index = find(abs(delta) >= 1);
assert(isequal(answer,[3 4;4 8]) && isequal(rows(1,:),[0 0]))
assert(isequal(size(allPairs),[3 3]) && isequal(delta,[0;1;0]) && isequal(index,2))
fprintf('exercises: peaks=%s, residual=%s mV, hit=%d\n',mat2str(answer),mat2str(delta),index)

% 换用不同方向的下标，区分数字位置和逻辑条件。
col = [3;6;7];
row = [3 6 7];
assert(isequal(col([3 1]),[7;3]) && isequal(row([3;1]),[7 3]))
assert(isequal(find([0 -1 7]),[2 3]))
assert(isequal(find([0 -1 7] ~= -1),[1 3]) && isequal(find([0;-1;7] ~= -1),[1;3]))
fprintf('orientation: from column=%s, from row=%s\n',mat2str(col([3 1])),mat2str(row([3;1])))
fprintf('positions: nonzero=%s, valid=%s\n',mat2str(find([0 -1 7])),mat2str(find([0 -1 7] ~= -1)))

% 表达式里同样的十进制数字，未必能用二进制精确表示。
r = [4.75 5.25 5.5] - 5;
outside = abs(r) > 0.25;
assert(isequal(outside,[false false true]) && 5.25-5 == 0.25)
assert(5.2-5 > 0.2 && ~(52-50 > 2))
fprintf('edge: outside=%s, 5.2-5=%.17g, 5.25-5=%.17g\n',mat2str(outside),5.2-5,5.25-5)

% 删掉一个并列峰值，筛选后的下标仍须映射回原始帧号。
buf(7) = -1;
D = reshape(buf,[],2);
ok = D(:,2) ~= -1;
id = find(ok);
rows = D(ok,:);
hit = rows(:,2) == max(rows(:,2));
answer = [id(hit) rows(hit,1)];
assert(isequal(id,[1;4]) && isequal(answer,[4 8]))
fprintf('one peak: id=%s, answer=%s\n',mat2str(id),mat2str(answer))
% 对称容差检查既要拦住正向，也要拦住负向的超差。
steps = [52 47 53]-50;
assert(isequal(abs(steps)>2,[false true true]))
disp(steps*0.1)
disp('P04_LAB_OK')
