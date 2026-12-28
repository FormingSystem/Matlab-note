function [d,mm] = route76(rule,span)
    d = -1;
    d = travel75(rule,span(1),span(2));
    mm = 1000*d;
end
