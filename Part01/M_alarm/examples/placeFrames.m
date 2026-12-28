function [c,x] = placeFrames(R,n)
% R 每行是整秒和原码。n 为从第 0 秒起的计划帧数。
% SPDX-License-Identifier: Apache-2.0
    validateattributes(n,{'double'}, ...
        {'scalar','real','finite','integer','positive'})
    validateattributes(R,{'double'}, ...
        {'2d','real','finite','ncols',2,'integer'})
    t = R(:,1);
    v = R(:,2);
    assert(all(t >= 0 & t < n),'时刻超出计划')
    assert(numel(unique(t)) == numel(t),'时刻重复')
    assert(all(ismember(v,[-1 1:7])),'码值非法')
    c = NaN(n,1);
    c(t+1) = v;
    x = NaN(n,1);
    ok = c >= 1 & c <= 7;
    x(ok) = 0.5*c(ok);
end
