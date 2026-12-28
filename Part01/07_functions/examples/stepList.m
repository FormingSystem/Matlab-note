function [a,varargout] = stepList(x)
    a = x;
    for k = 1:nargout-1
        varargout{k} = x + k;
    end
end
