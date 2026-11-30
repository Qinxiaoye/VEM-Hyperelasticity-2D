function [dphi_x,dphi_y,Pis,Pi] = calculatePi(elemID,centroid,diameter,node,elem)
% Compute the scalar linear polynomial projection and its gradients.

index = elem{elemID};
Nv = length(index);
hE = diameter(elemID);
xE = centroid(elemID,1); yE = centroid(elemID,2);

x = node(index ,1); y = node(index ,2);

Ndof = Nv; 

D = [1.0+0*x, (x-xE)./hE, (y-yE)./hE];

% calculate B

Gradm = [0 0; 1./hE*[1, 0]; 1./hE*[0, 1]]; % k = 1
rotid1 = [Nv,1:Nv-1]; rotid2 = [2:Nv,1]; % ending and starting indices
normVec = 0.5*[y(rotid2)-y(rotid1), x(rotid1)-x(rotid2)]'; % a rotation of edge vector
B = Gradm*normVec; % B

% constraint
Bs = B;  Bs(1,:) = 1/Nv;
% consistency relation
G = B*D;  Gs = Bs*D;

Pis = Gs\Bs;
Pi = D*Pis;

dM = [[0+0*x, 0+0*x];[1+0*x, 0+0*x]./hE;[0+0*x, 1+0*x]./hE];


dMx = reshape(dM(:,1),Ndof,[]);
dMy = reshape(dM(:,2),Ndof,[]);

dphi_x = dMx*Pis;
dphi_y = dMy*Pis;
