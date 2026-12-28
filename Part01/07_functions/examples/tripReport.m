function report = tripReport(A)
    report = zeros(size(A,1),2);
    for r = 1:size(A,1)
        row = A(r,:);
        hit = firstTrip(row);
        report(r,1) = hit(1);
        report(r,2) = sum(row ~= -1);
    end
end
