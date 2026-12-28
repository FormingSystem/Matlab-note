function [k,sec] = alarm78(A,g,u,hi)
one77(hi)
[t,Y] = table78(A,g,u);
m = size(Y,2);
k = zeros(1,m);
sec = NaN(1,m);
for j = 1:m
    [k(j),sec(j)] = ...
        hit78(t,Y(:,j),hi);
end
end
