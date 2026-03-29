function [Output,SYST] =EKF(Input,SYST,Mode)
u=Input.datain;
[~,nums_input]=size(Input.datain);

if strcmp(Mode,'Learning')==1
T=Input.dataout;
[~,nums_output]=size(Input.dataout);
if isempty(SYST)==1
nums_membership=[];
mm=[2,2,2,2];%nums of fuzzy membership function for each input variables
for i=1:nums_input
nums_membership=[nums_membership,mm(i)];
end
net=createnf(nums_input,nums_output,nums_membership);
total_rules=1;
%for i=1:length(nums_membership)
%total_rules=total_rules*nums_membership(i);
%end
%net.P=eye(total_rules)*1e5;
else
nums_membership=SYST.numberofMFs;
net=SYST;

end
total_rules=1;
for i=1:length(nums_membership)
total_rules=total_rules*nums_membership(i);
end

%%% Process Noise Covariance Q
Q=0.1*1e5*eye(2*total_rules);
%%% Measurement Noise Covariance R
R=1e4;
for j=1
    net.P=eye(2*total_rules)*1e5;
    for i=1:length(T)
        if nums_input==2
        [out(i),net]=evalnf1(net,u(i,:),u(i,:));
        elseif nums_input==3
        [out(i),net]=evalnf1(net,u(i,:,:),u(i,:,:));
        else
        [out(i),net]=evalnf1(net,u(i,:,:,:),u(i,:,:,:));
        end
        e(i)=T(i)-out(i);
        e1(i)=T(i)-out(i);
        %net=kalman(net,[u(i) y(i-1) ],e(i),e(i),R,Q,Ra1,Qa1,Ra2,Qa2,Rm,Qm,Rd,Qd);%trian the parameters and denoise
        if nums_input==2
            net=kalman_ckf(net,u(i,:),T(i),e(i),R,Q);%trian the parameters and denoise
        elseif nums_input==3
            net=kalman_ckf(net,u(i,:,:),T(i),e(i),R,Q);%trian the parameters and denoise
        else
            net=kalman_ckf(net,u(i,:,:,:),T(i),e(i),R,Q);%trian the parameters and denoise 
        end
        SYST=net;
        Output.Ye=out'; 
    end
end   
end

if strcmp(Mode,'Testing')==1
for i=1:length(Input.datain)
    if nums_input==2
        [out(i) SYST]=evalnf1(SYST,u(i,:),u(i,:));
        elseif nums_input==3
        [out(i)  SYST]=evalnf1(SYST,u(i,:,:),u(i,:,:));
        else
        [out(i)  SYST]=evalnf1(SYST,u(i,:,:,:),u(i,:,:,:));
    end
end
 Output.Ye=out';
end