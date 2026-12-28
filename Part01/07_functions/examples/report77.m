function report77(c)
try
    n = codes77(c);
    disp(n)
catch ME
    if ~strcmp(ME.identifier, ...
            'ADC:Range')
        rethrow(ME)
    end
    disp(ME.identifier)
    disp(ME.message)
end
end
