function [elemK,elemInterF,Sigma] = elemK_GN(elemID,DispE,Pis_all,Pi_all,elemGeom,ndim,mat)
% Return the element tangent, internal force, and Cauchy stress for plane strain.


diameter = elemGeom.diameter;  
Area = elemGeom.area;


Pis = Pis_all{elemID};
Pi = Pi_all{elemID};

%% Evaluate the consistency contribution.
Nv = size(DispE,1);
hE = diameter(elemID);
area = Area(elemID);

Ndof = 2*Nv;

Pi = blkdiag(Pi,Pi);
II = eye(size(Pi));

dM = 1/hE*[0,0;1,0;0,1];
dPi = blkdiag(dM'*Pis,dM'*Pis);
% calculate F
D = dM'*Pis*DispE;
F = eye(2)+D';
if det(F) <= 0
    error('Nonpositive deformation Jacobian in element %d.',elemID);
end
% calculate S and D
F_temp = [F, [0; 0]];
F = [F_temp; [0 0 1]];
[S2,C]=neo_hooke(m_2_v9(F'*F),mat);
S2 = v9_2_m(S2);
S2 = S2(1:ndim,1:ndim);
I = blkdiag(S2,S2);
C = C([1,2,4],[1,2,4]); % Extract 2D part.
% calculate K
A1 = [F(1,1),0;0,F(1,2);F(1,2),F(1,1)];
A2 = [F(2,1),0;0,F(2,2);F(2,2),F(2,1)];
A = [A1,A2];
Kc = area*(dPi'*(A'*C*A+I)*dPi);
elemInterF = area*((dPi'*A')*[S2(1,1);S2(2,2);S2(1,2)]);

% stabilization
C0 = [mat(2)+2*mat(1),mat(2),0;mat(2),mat(2)+2*mat(1),0;0,0,mat(1)];
A0 = [1,0,0,0;0,0,0,1;0,1,1,0];
K0 = area*dPi'*A0'*C0*A0*dPi;
alpha = norm(diag(K0))/Ndof;
Ks = alpha * ((II - Pi)' * (II - Pi));

elemK = Kc+Ks;
elemInterF = elemInterF+Ks*DispE(:);

%% calculate stress for each node

D = dM'*Pis*DispE;
F = eye(2)+D';
if det(F) <= 0
    error('Nonpositive deformation Jacobian in element %d.',elemID);
end
F_temp = [F, [0; 0]];
F = [F_temp; [0 0 1]];
[S2,~]=neo_hooke(m_2_v9(F'*F),mat);
S2 = v9_2_m(S2);
detC=det(F'*F); J=sqrt(detC);
sigma = 1/J*F*S2*F';
Sigma = [sigma(1,1),sigma(2,2),sigma(1,2)];



