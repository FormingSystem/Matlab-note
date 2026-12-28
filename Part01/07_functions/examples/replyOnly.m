function y = replyOnly(x)
    if nargout == 0
        disp("只作记录")
    else
        y = x + 1;
    end
end
