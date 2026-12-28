function y = strict77(x)
validateattributes(x,{'double'}, ...
    {'size',[1 2],'real','finite'})
y = x;
end
