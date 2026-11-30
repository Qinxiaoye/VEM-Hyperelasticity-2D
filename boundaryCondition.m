function[KNew,FNew] = boundaryCondition(K,F,fixDof,gievDisp,m)
% Apply prescribed displacement values to a linear system.

KNew = K;
FNew = F;

if m == 1

    FNew(fixDof) = gievDisp;

    KNew(fixDof,:) = 0;
    KNew = KNew+sparse(fixDof,fixDof,ones(size(fixDof,1),1),size(K,1),size(K,1));

else % Penalty enforcement
    alpha=max(K(:))*1e3;
    for n = 1:length(fixDof)
        dof = fixDof(n);
        KNew(dof,dof) = alpha*K(dof,dof);
        FNew(dof) = alpha*K(dof,dof)*gievDisp(n);
    end
end