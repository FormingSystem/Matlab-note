function [v,k] = peak78(x)
v = 0; k = 0;
if isempty(x)
    return
end
[v,k] = max(x);
end
