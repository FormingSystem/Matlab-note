function old = previous73(x)
    persistent ready last
    if isempty(ready)
        last = -1;
        ready = true;
    end
    old = last;
    last = x;
end
