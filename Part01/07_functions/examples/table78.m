function [t,Y] = table78(A,g,u)
% u 是每个时间单位对应的秒数。
t = seconds78(A,u);
m = size(A,2)-1;
validateattributes(g,{'double'}, ...
    {'size',[1 m],'real','finite'})
Y = zeros(size(A,1),m);
for j = 1:m
    f = @(x) g(j)*x;
    Y(:,j) = col78(f,A(:,j+1));
end
end
