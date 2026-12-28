function d = readings77(v)
v = strict77(v);
if any(v < 0 | v > 3.3)
    error('ADC:Voltage','电压超界')
end
d = v(2)-v(1);
end
