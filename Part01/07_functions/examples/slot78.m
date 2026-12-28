function [y,varargout]=slot78(x, ...
        varargin)
g = 1;
if nargin > 1, g = varargin{1}; end
y = g*x;
if nargout > 1
    varargout{1} = nargin;
end
if nargout > 2
    varargout{2} = g;
end
end
