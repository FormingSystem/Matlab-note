%% 【01】更新前记一笔
x = [2 4 1];
s = 0;
h = zeros(size(x));
for k = 1:numel(x)
    h(k) = s;
    s = s + x(k);
end
disp(h)
disp(s)

%% 【02】更新后记一笔
x = [2 4 1];
s = 0;
h = zeros(size(x));
for k = 1:numel(x)
    s = s + x(k);
    h(k) = s;
end
disp(h)
disp(s)

%% 【03】把旧值留到更新后
x = [2 4 1];
s = 0;
for k = 1:numel(x)
    old = s;
    s = s + x(k);
    disp([k old x(k) s])
end

%% 【04】没有一笔输入
x = zeros(1,0);
s = 0;
h = zeros(size(x));
for k = 1:numel(x)
    s = s + x(k);
    h(k) = s;
end
disp([s size(h)])

%% 【05】累计达标笔数
x = [3 2 4 3];
hits = 0;
for k = 1:numel(x)
    if x(k) >= 3
        hits = hits + 1;
    end
    disp([k x(k) hits])
end

%% 【06】当前连续长度
x = [3 2 4 3];
len = 0;
for k = 1:numel(x)
    if x(k) >= 3
        len = len + 1;
    else
        len = 0;
    end
    disp([k x(k) len])
end

%% 【07】误把初值写在循环里
x = [3 2 4 3];
for k = 1:numel(x)
    len = 0;
    if x(k) >= 3
        len = len + 1;
    end
    disp([k x(k) len])
end

%% 【08】从段外进入段内
x = [3 4 2 3];
inside = false;
for k = 1:numel(x)
    ok = x(k) >= 3;
    enter = ~inside && ok;
    leave = inside && ~ok;
    inside = ok;
    disp([k enter leave inside])
end

%% 【09】只查第一次
x = [3 3 3 2 3 3];
len = 0; first = 0; seen = 0;
for k = 1:numel(x)
    seen = seen + 1;
    if x(k) >= 3
        len = len + 1;
    else
        len = 0;
    end
    if len == 2, first = k; break, end
end
disp([first seen len])

%% 【10】保留首次并读完整批
x = [3 3 3 2 3 3];
len = 0; first = 0;
for k = 1:numel(x)
    if x(k) >= 3
        len = len + 1;
    else
        len = 0;
    end
    if first == 0 && len == 2
        first = k;
    end
    disp([k len first])
end

%% 【11】同一段反复登记
x = [3 3 3];
len = 0; first = 0;
for k = 1:numel(x)
    if x(k) >= 3
        len = len + 1;
    else
        len = 0;
    end
    if len >= 2
        first = k;
    end
    disp([k len first])
end

%% 【12】另一段再次登记
x = [3 3 2 3 3];
len = 0; first = 0;
for k = 1:numel(x)
    if x(k) >= 3
        len = len + 1;
    else
        len = 0;
    end
    if len == 2
        first = k;
    end
    disp([k len first])
end

%% 【13】零从哪里来
x = [3 -1 3];
len = 0; h = zeros(size(x));
w = zeros(size(x));
for k = 1:numel(x)
    if x(k) == -1, continue, end
    if x(k) >= 3
        len = len + 1;
    else
        len = 0;
    end
    h(k) = len; w(k) = 1;
end
disp([h; w])

%% 【14】给每一笔写结果
x = [3 -1 3];
len = 0; h = zeros(size(x));
w = zeros(size(x));
for k = 1:numel(x)
    if x(k) >= 3
        len = len + 1;
    else
        len = 0;
    end
    h(k) = len; w(k) = 1;
end
disp([h; w])

%% 【15】筛选后的第二笔
x = [-1 3 3];
id = 1:numel(x);
keep = x ~= -1;
y = x(keep);
id = id(keep);
disp(y)
disp(id)
if numel(id) >= 2
    disp([2 id(2)])
end

%% 【16】位置还原了，相邻吗
x = [3 -1 3];
id = 1:numel(x);
keep = x ~= -1;
y = x(keep);
id = id(keep);
disp(y)
disp(id)
if numel(id) >= 2
    disp([id(2) id(2)-id(1)])
end

%% 【17】提前退出留下的零
x = [3 3 2];
h = zeros(size(x)); w = h; len = 0;
for k = 1:numel(x)
    if x(k) >= 3
        len = len + 1;
    else
        len = 0;
    end
    h(k) = len; w(k) = 1;
    if len == 2, break, end
end
disp([h; w])
disp(len)

%% 【18】按笔、按对和按段
x = [3 3 3 2 3 3];
len = 0; hits = 0; pairs = 0; runs = 0;
for k = 1:numel(x)
    if x(k) >= 3
        len = len + 1;
        hits = hits + 1;
    else
        len = 0;
    end
    pairs = pairs + (len >= 2);
    runs = runs + (len == 2);
    disp([k len hits pairs runs])
end

%% 【19】每路各算一次
A = [2 3 3; 4 2 5];
for r = 1:size(A,1)
    len = 0;
    for k = 1:size(A,2)
        if A(r,k) >= 3
            len = len + 1;
        else
            len = 0;
        end
        disp([r k len])
    end
end

%% 【20】同一路分两批到达
a = [2 3 3]; b = [4 2 5];
len = 0; base = 0;
for batch = 1:2
    if batch == 1, x = a;
    else, x = b; end
    for k = 1:numel(x)
        if x(k) >= 3, len = len + 1;
        else, len = 0; end
        disp([batch k base+k len])
    end
    base = base + numel(x);
end

%% 【21】逐批显示各自的记录
a = [2 3 3]; b = [4 2 5];
len = 0;
for batch = 1:2
    if batch == 1, x = a;
    else, x = b; end
    h = zeros(size(x));
    for k = 1:numel(x)
        if x(k) >= 3, len = len + 1;
        else, len = 0; end
        h(k) = len;
    end
    disp(h)
end

%% 【22】R1　先记还是后记
x = [1 4 2];
s = 5;
for k = 1:numel(x)
    old = s;
    s = s - x(k);
    disp([k old s])
end

%% 【23】R2　位置为何变了
x = [2 4 5];
pos = 0;
for k = 1:numel(x)
    if x(k) >= 4
        pos = k;
    end
end
disp(pos)

%% 【24】P1　连续三笔低读数
x = [1 -1 0 1 1 2 0 1];
len = 0; low = 0; first = 0;
for k = 1:numel(x)
    if x(k) >= 0 && x(k) < 2
        len = len + 1; low = low + 1;
    else
        len = 0;
    end
    if first == 0 && len == 3
        first = k;
    end
end
disp([first low])

%% 【25】P2　每路有几段
A = [3 3 2 4 5 2 3; 3 -1 3 3 2 3 2];
n = zeros(size(A,1),1);
for r = 1:size(A,1)
    len = 0;
    for k = 1:size(A,2)
        if A(r,k) >= 3
            len = len + 1;
        else, len = 0;
        end
        n(r) = n(r) + (len == 2);
    end
end
disp(n)
