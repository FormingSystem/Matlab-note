function t = seconds78(A,u)
validateattributes(A,{'double'}, ...
    {'2d','nonempty','real','finite'})
assert(size(A,2)>1,'Log:Width', ...
    '至少要有一路读数。')
one77(u)
assert(u>0,'Log:Unit','须为正。')
a = A(:,1);
order78(a)
t = (a-a(1))*u;
mustBeFinite(t)
order78(t)
end
