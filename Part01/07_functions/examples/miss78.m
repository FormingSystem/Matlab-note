function [v,k] = miss78(x)
v = 0;
if isempty(x)
    return
end
[v,k] = max(x);
end
