function d = sample75(t,p,a,b)
    ia = (t == a);
    ib = (t == b);
    d = [];
    if sum(ia)==1 && sum(ib)==1
        d = p(ib)-p(ia);
    end
end
