function n = codes77(c)
validateattributes(c,{'double'}, ...
    {'nonempty','real','finite', ...
     'integer','row'})
ok = (c >= 0) & (c <= 7);
if ~all(ok)
    k = find(~ok,1);
    error('ADC:Range', ...
        '第 %d 笔码值为 %g。',k,c(k))
end
n = numel(c);
end
