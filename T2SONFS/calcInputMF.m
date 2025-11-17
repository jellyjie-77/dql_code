function MFValues = calcInputMF(MFType, input)
%在上述代码中，根据输入MF的类型，使用不同的隶属度函数计算输入MF的隶属度值。
%例如，对于高斯型MF（gaussmf），输入包括中心和标准差参数以及要计算隶属度值的数据，
%然后使用gaussmf函数计算隶属度值。
    switch MFType
        case 'gaussmf'
            sigma = input(2);
            center = input(1);
            MFValues = gaussmf(input(3:end), [sigma, center]);
        case 'gbellmf'
            a = input(1);
            b = input(2);
            c = input(3);
            MFValues = gbellmf(input(4:end), [a, b, c]);
        case 'trimf'
            a = input(1);
            b = input(2);
            c = input(3);
            MFValues = trimf(input(4:end), [a, b, c]);
        case 'trapmf'
            a = input(1);
            b = input(2);
            c = input(3);
            d = input(4);
            MFValues = trapmf(input(5:end), [a, b, c, d]);
        otherwise
            error('Invalid input MF type!');
    end
end
