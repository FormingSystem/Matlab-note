function n = ticks77(M)
validateattributes(M,{'double'}, ...
    {'2d','ncols',2,'real','finite'})
t = M(:,1);
k = find(diff(t) <= 0,1);
if ~isempty(k)
    error('Time:Step', ...
        '第 %d、%d 帧时间有误。', ...
        k,k+1)
end
n = size(M,1);
end
