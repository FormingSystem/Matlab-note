T = readtable('blank.csv');
U = readtable('lost.csv');
rows = [height(T) height(U)]
entry = T{3,:}
missing = setdiff((0:4)',U.time_s)
