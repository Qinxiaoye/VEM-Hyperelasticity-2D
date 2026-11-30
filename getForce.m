function ff = getForce(nodeNew,sumNode,elem,press,direction)
% Integrate prescribed reference edge tractions into the nodal force vector.


ff = zeros(sumNode*2,1);
sumP = size(press,1);

nip = 2;
x  = [-1; 1]/sqrt(3);
w = [1; 1];


for n = 1:sumP
    p = zeros(2,1);
    elemID = press(n,1);
    faceID = press(n,2);
    value = press(n,3);
    index = elem{elemID};

    Nv = length(index);
    v1 = 1:Nv; v2 = [2:Nv,1]; % loop index for vertices or edges

    elem1 = [v1(:), v2(:)];
    faceNode = elem1(faceID,:);
    faceNodeID = index(faceNode);
    edgeNodeCoor = nodeNew(faceNodeID,:);
    
    
    L = nodeNew(faceNodeID(1:2),:);
    L = (L(1,:)-L(2,:));
    Normal = [L(2),-L(1)]/norm(L);
    for m = 1:nip
        N = fun(x(m),0,0,1,2);
        dN = dfunc(x(m),0,0,1,2);
        J = sqrt((dN'*edgeNodeCoor(:,1))^2+(dN'*edgeNodeCoor(:,2))^2);
        p = p+w(m)*N*value*J;
    end
    if strcmp(direction,'normal')
        ff(faceNodeID) = ff(faceNodeID)+p*Normal(1);
        ff(faceNodeID+sumNode) = ff(faceNodeID+sumNode)+p*Normal(2);
    elseif strcmp(direction,'x')
        ff(faceNodeID) = ff(faceNodeID)+p;
    elseif strcmp(direction,'y')
        ff(faceNodeID+sumNode) = ff(faceNodeID+sumNode)+p;
    end
end
ff = sparse(ff);

end

