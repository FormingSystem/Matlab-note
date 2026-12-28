function [first,w] = firstLevel(x)
% 第 0 秒起每秒一项，单位 mA。无有效读数处为 NaN。
% SPDX-License-Identifier: Apache-2.0
    validateattributes(x,{'double'},{'column','real'})
    assert(~any(isinf(x)),'电流不能是无穷值')
    hi = x >= 2.5;
    w = hi(1:end-1) & hi(2:end);
    first = NaN;
    j = find(w,1);
    if ~isempty(j)
        t = (0:numel(x)-1).';
        first = t(j+1);
    end
end
