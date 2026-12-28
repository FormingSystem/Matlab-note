function d = checked77(f,a,b)
arguments
    f {mustBeA(f,'function_handle')}
    a {one77}
    b {one77}
end
assert(a <= b,'Move:Order','时刻逆序')
u = at77(f,a);
v = at77(f,b);
d = v-u;
assert(isfinite(d),'Move:Diff','溢出')
end
