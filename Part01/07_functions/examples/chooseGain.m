function y = chooseGain(x,g)
    if x == 0
        y = 0;
    else
        y = x * g;
    end
end
