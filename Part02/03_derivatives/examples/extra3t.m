%% 【01】 T1 缓存告警与整秒采样
for last = [3 1]
    for B = [72 73 74]
        t = []; fprintf('%ds B=%d',last,B)
        if B<=73
            t = unique(1.5+[-1 1]*sqrt(73-B)/2);
            t = t(t>=0 & t<=last);
        end
        if isempty(t)
            fprintf('  none\n')
        else
            fprintf('  t=%.1f v=%+d',[t;12-8*t])
            fprintf('\n')
        end
    end
end

%% 【02】 T1 整秒检测与漏报
t = 0:3;
q = 64+12*t-4*t.^2;
B = [72;73;74];
seen = any(q>=B,2);
gt = any(q>B,2);
miss = (B<=73) & ~seen;
lost = (B<73) & ~gt;
fprintf('q: %d %d %d %d\n',q)
fprintf(' B  ge gt miss_ge miss_gt\n')
fprintf('%2d %3d %2d %7d %7d\n', ...
    [B seen gt miss lost].')

%% 【03】 T2 双滑块的位移与速度
x = uint8([60 98 99 100 101]);
x = double(x);
y = nan(size(x));
v = y; s = y;
i0 = x<=100;
y(i0) = sqrt(10000-x(i0).^2);
iv = i0 & y>0;
v(iv) = -2*x(iv)./y(iv);
dy = v*1;
i1 = i0 & (x+2<=100);
s(i1) = sqrt(10000-(x(i1)+2).^2)-y(i1);
fprintf('  x     y      v     dy      s\n')
fprintf('%3d %5.2f %6.2f %6.2f %6.2f\n', ...
    [x;y;v;dy;s])
