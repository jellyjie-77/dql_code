function MFValues = calcOutputMF(MFType, input, params)
%在上述代码中，根据输出MF的类型，使用不同的隶属度函数计算输出MF的隶属度值。例如，对于常数型MF（constant），
%参数params就是常数值，对于线性型MF（linear），参数params包括斜率a和截距b，使用这两个参数计算隶属度值。
    switch MFType
        case 'constant'
            MFValues = params;
        case 'linear'
            a = params(1);
            b = params(2);
            MFValues = a * input + b;
        case 'sigmoid'
            a = params(1);
            b = params(2);
            c = params(3);
            d = params(4);
            MFValues = c./(1 + exp(-a*(input-b))) + d;
        otherwise
            error('Invalid output MF type!');
    end
end
