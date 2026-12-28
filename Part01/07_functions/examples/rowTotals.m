function [s,varargout] = rowTotals( ...
        b,varargin)
    s = b;
    for j = 1:nargin-1
        u = sum(varargin{j});
        s = s + u;
        if j < nargout
            varargout{j} = u;
        end
    end
end
