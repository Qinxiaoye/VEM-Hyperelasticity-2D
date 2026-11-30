% Solve the first-order polygonal VEM plane-strain hyperelastic example.
clear;

k = 1; % k=1

ndf = 2;
ndim = 2;

load( "mesh.mat");


sumElem = size(elem,1);

% Material parameters:
mu = 40;
lambda = 100;
mat = [mu, lambda];


% showmesh(node,elem); % Display the mesh.

%Applied reference traction
%Select loaded boundary nodes.
p = -20; % Pressure
nodePress = find(node(:,1)>1.99); % Nodes on the loaded boundary

nodeL = find(node(:,1)<-1.99);
sL = size(nodeL,1);
fixNode = [nodeL,ones(sL,1),zeros(sL,1);... % Prescribed x displacement
        nodeL,2*ones(sL,1),zeros(sL,1)]; % Prescribed y displacement

%Solution setup 
sumNode = size(node,1);

% Find loaded element edges.
pface = findFace(node,elem,nodePress);
press = [pface,ones(size(pface,1),1)*p];
nodeForce = getForce(node,sumNode,elem,press,'normal'); % Direction: x, y, or normal (positive inward for CCW polygons).

fixMes = [fixNode(:,1)+(fixNode(:,2)-1)*sumNode,fixNode(:,3)];


[Pis_all,Pi_all,elemGeom,ku,kv,nnz] = globalMes(node,elem,ndf);
% Newton iteration
% time step
dt = 0.1; % [s]. Many steps are needed when truss areas are different.
total_t = 1; % [s].
N_steps = round(total_t / dt);
% Tolerances:
error_tol = 1.e-5; % Error tolerance for Newton's iteration.
max_iter = 100;

U = zeros(sumNode*ndim,1);
fprintf(1,'start iterating\n')


for step=1:N_steps % Time stepping.
    
    times2 = 0;
    iterationError = zeros(max_iter,1);
    for iter=1:max_iter
        % Assemble the tangent stiffness.
        ka = zeros(nnz,1);
        ia = 0;
        interF = zeros(sumNode*ndim,1);
        S = zeros(sumNode,3);
        for elemID = 1:sumElem
            index = elem{elemID};
            elemDof = [index, index+sumNode];
            elemNode = index;
            Ndof = length(elemDof);
            
            DispE = [U(elemNode,:),U(elemNode+sumNode,:)];
            [elemK,elemInterF,Sigma]=elemK_GN(elemID,DispE,Pis_all,Pi_all,elemGeom,ndim,mat);


            ka(ia+1:ia+Ndof^2) = elemK(:);
            ia = ia + Ndof^2;

            interF(elemDof) = interF(elemDof)+elemInterF;
            S(index,:) = S(index,:)+Sigma;
        end

        K = sparse(ku,kv,ka);
        F = K*sparse(U)+nodeForce*step/N_steps+sparse(-interF);
        [K,F] = boundaryCondition(K,F,fixMes(:,1),fixMes(:,2)*step/N_steps,1);
        UNew = full(K\F);
        err = norm(UNew-U)/max(1,norm(UNew));
        iterationError(iter) = err;
        U = UNew;
        times2 = times2+1;
        
        ux = UNew(1:sumNode);
        uy = UNew(sumNode+1:end);
        
        if err<error_tol
            break
        end
    end
    if err >= error_tol
        error('Newton iteration failed at load step %d.',step);
    end
    fprintf('STEP= %2d && cor=%2d && error= %15.10f\n',step,times2,err);


end



S = zeros(sumNode,3);
for elemID = 1:sumElem
    index = elem{elemID};
    DispE = [U(index),U(index+sumNode)];
    [~,~,Sigma] = elemK_GN(elemID,DispE,Pis_all,Pi_all,elemGeom,ndim,mat);
    S(index,:) = S(index,:)+Sigma;
end
nodeMes = zeros(sumNode,1);
for elemID = 1:sumElem
    index = elem{elemID};
    nodeMes(index) = nodeMes(index)+1;
end
sxx = S(:,1)./nodeMes;
syy = S(:,2)./nodeMes;
sxy = S(:,3)./nodeMes;



showsolution(node+[ux,uy],elem,uy);

% showsolution(node+[ux(1:sumNode),uy(1:sumNode)],elem,sxy);





