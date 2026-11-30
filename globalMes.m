function [Pis_all,Pi_all,elemGeom,ku,kv,nnz] = globalMes(node,elem,ndf)
% Precompute element projections, geometry, and sparse assembly indices.

elemLen = cellfun('length',elem); 

% Polynomial degree k = 1.
nnz = sum((ndf*elemLen).^2);

sumNode = size(node,1);
sumElem = numel(elem);

Pis_all = cell(sumElem,1);
Pi_all = cell(sumElem,1);

elemGeom = elemGeometry(node, elem);
ku = zeros(nnz,1); kv = zeros(nnz,1);
ia = 0;
for elemID = 1:sumElem
    % for global stiffness matrix
    index = elem{elemID};
    elemDof = [index, index+sumNode];
    Ndof = length(elemDof);

    ku(ia+1:ia+Ndof^2) = reshape(repmat(elemDof, Ndof, 1), [], 1);
    kv(ia+1:ia+Ndof^2) = repmat(elemDof(:), Ndof, 1);

    ia = ia + Ndof^2;

    % Geometric information of an element



    % for first order
    [~,~,Pis,Pi] = calculatePi(elemID,elemGeom.centroid,elemGeom.diameter,node,elem);
    Pis_all{elemID} = Pis;
    Pi_all{elemID} = Pi;
end

