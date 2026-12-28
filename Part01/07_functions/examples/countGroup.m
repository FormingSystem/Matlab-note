function n = countGroup(id,varargin)
    n = zeros(1,nargin);
    n(1) = id;
    for k = 1:nargin-1
        n(k+1) = numel(varargin{k});
    end
end
