function r = rise77(t)
t = strict77(t);
assert(t(1) < t(2),'Time:Order', ...
    '终点 %g 必须晚于起点 %g。', ...
    t(2),t(1))
r = t(2)-t(1);
end
