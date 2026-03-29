function [Output,SYST] =EKF(Input,SYST,Mode)
rand('state',2)
[~,nums_input]=size(Input.datain);
nums_membership=[];
%mm=[3,2,3,2];%nums of membership function
mm=[2,2,2,2];%two membership functions for each variable
%mm=[3,3,3,3];
for i=1:nums_input
nums_membership=[nums_membership,mm(i)];
end
net=createnf(nums_input,nums_input,nums_membership);

m=[];
k=0;
%centers=[0 0.5 1 0.2 0.8 0 0.5 1 0.2 0.8];
centers=[0.2 0.8 0.2 0.8 0.2 0.8 0.2 0.8];

%centers=[0.1 0.9 0.1 0.9 0.1 0.9 0.1 0.9 ];
%centers=[0.4 0.6 0.4 0.6 0.4 0.6 0.4 0.6];
%centers=[0 0.5 0 0.5  0 0.5  0 0.5 ];
%centers=[0 0.5 1 0 0.5 1 0 0.5 1 0 0.5 1];
for i=1:nums_input
if i~=1;
k=k+nums_membership(i-1);
end
for j=1:nums_membership(i)
if i==1;
m=[m;centers(j)];
else
m=[m;centers(j+k)];
end
end
end
net.m=m;

d=[];
k=0;
%widths=[0.5 0.5 0.5 0.6 0.6 0.5 0.5 0.5 0.6 0.6];
%widths=[0.6 0.6 0.6 0.6 0.6 0.6 0.6 0.6];
%widths=[1 1 1 1 1 1 1 1];

widths=[1.5 1.5 1.5 1.5 1.5 1.5 1.5 1.5];
%widths=[1.5 1.5 1.5 1.5 1.5 1.5 1.5 1.5 1.5 1.5 1.5 1.5];
%widths=[0.4 0.4 0.4 0.4 0.4 0.4 0.4 0.4];
%widths=[0.5 0.5 0.5 0.5 0.5 0.5 0.5 0.5 0.5 0.5 0.5 0.5];
for i=1:nums_input
if i~=1;
k=k+nums_membership(i-1);
end
for j=1:nums_membership(i)
if i==1;
d=[d;widths(j)];
else
d=[d;widths(j+k)];
end
end
end
net.d=d;

a1=[];
k=0;
%centers_factor=[1 1 1 1 1 1 1 1 1 1 1 1];
centers_factor=[1 1 1 1 1 1 1 1 ];
for i=1:nums_input
if i~=1;
k=k+nums_membership(i-1);
end
for j=1:nums_membership(i)
if i==1;
a1=[a1;centers_factor(j)];
else
a1=[a1;centers_factor(j+k)];
end
end
end

net.a1=a1;

a2=[];
k=0;
%widths_factor=[1 1 1 1 1 1 1 1 1 1 1 1];
widths_factor=[1 1 1 1 1 1 1 1];
for i=1:nums_input
if i~=1;
k=k+nums_membership(i-1);
end
for j=1:nums_membership(i)
if i==1;
a2=[a2;widths_factor(j)];
else
a2=[a2;widths_factor(j+k)];
end    
end
end
net.a2=a2;

sa1=size(net.alpha,1);
ca1=size(net.alpha,2);
net.alpha=[rand(sa1,1) zeros(sa1,ca1-1)];

for i=1:nums_input
u(:,i)=Input.datain(:,i);
end

if strcmp(Mode,'Learning')==1 
T=Input.dataout;
end

total_rules=1;
for i=1:length(nums_membership)
total_rules=total_rules*nums_membership(i);
end

% 0.905 0.028 2.632 0.303 0.587 -0.457 0.528 0.047 1.452 0.695 0.58 
% 4.046 0.11 -0.048 0.017

temp1=[];temp2=[];R=1e1;Q=0.1*eye(total_rules*(nums_input+1));Ra1=10;
Qa1=0.1*eye(length(a1));Ra2=10;Qa2=0.1*eye(length(a2));Rd=10;Qd=0.1*eye(length(d));
Rm=10;Qm=0.1*eye(length(m));

if strcmp(Mode,'Learning')==1
if isempty(SYST)==1
for j=1:2
    net.P=eye(sa1*ca1)*1e5;
    net.Pa1=eye(length(a1))*10;
    net.Pa2=eye(length(a2))*10;
    net.Pd=eye(length(d))*10;
    net.Pm=eye(length(m))*10;
    for i=1:length(T)
        if nums_input==2
        [out(i),yll1,yuu1, net]=evalnf1(net,u(i,:),u(i,:));
        elseif nums_input==3
        [out(i),yll1,yuu1, net]=evalnf1(net,u(i,:,:),u(i,:,:));
        else
        [out(i),yll1,yuu1, net]=evalnf1(net,u(i,:,:,:),u(i,:,:,:));
        end
        %e(i)=T(i)-out(i);
        %e1(i)=T(i)-out(i);
        %net=kalman(net,[u(i) y(i-1) ],e(i),e(i),R,Q,Ra1,Qa1,Ra2,Qa2,Rm,Qm,Rd,Qd);%trian the parameters and denoise
        if nums_input==2
        net=kalman_ukf(net,u(i,:),T(i),R,Q,Ra1,Qa1,Ra2,Qa2,Rm,Qm,Rd,Qd);%trian the parameters and denoise
        elseif nums_input==3
            net=kalman_ukf(net,u(i,:,:),T(i),R,Q,Ra1,Qa1,Ra2,Qa2,Rm,Qm,Rd,Qd);%trian the parameters and denoise
        else
            net=kalman_ukf(net,u(i,:,:,:),T(i),R,Q,Ra1,Qa1,Ra2,Qa2,Rm,Qm,Rd,Qd);%trian the parameters and denoise 
        end
        
        for jj=1:length(net.a1)
            if net.a1(jj)>2;
                net.a1(jj)=2;
            end
            if net.a2(jj)<0.5
                net.a2(jj)=0.5;
            end
        end
       
       
        SYST=net;
        Output.Ye=out'; 
    end
end
else
net=UpdatingEKF(net,u,T,SYST,R,Q,Ra1,Qa1,Ra2,Qa2,Rm,Qm,Rd,Qd);
SYST=net;
end
end
if strcmp(Mode,'Testing')==1
for i=1:length(Input.datain)
    if nums_input==2
        [out(i) yl(i) yu(i) SYST]=evalnf1(SYST,u(i,:),u(i,:));
        elseif nums_input==3
        [out(i) yl(i) yu(i) SYST]=evalnf1(SYST,u(i,:,:),u(i,:,:));
        else
        [out(i) yl(i) yu(i) SYST]=evalnf1(SYST,u(i,:,:,:),u(i,:,:,:));
    end
end
 Output.Ye=out';
end