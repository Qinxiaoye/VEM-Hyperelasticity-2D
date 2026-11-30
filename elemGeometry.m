function elemGeom = elemGeometry(node, elem)
% ELEMGEOMETRY computes geometric properties of 2D polygons.
%
% INPUTS:
%   node     - N x 2 nodal coordinates
%   elem     - Element connectivity (cell or matrix)
%
% OUTPUTS:
%   elemGeom.centroid - NT x 2 element centroids
%   elemGeom.area     - NT x 1 element areas
%   elemGeom.diameter - NT x 1 element diameters

%% Convert element connectivity to cell array

if ~iscell(elem)
    elem = num2cell(elem, 2);
end

sumElem = numel(elem);

%% Initialize geometric properties

centroid = zeros(sumElem, 2);
area     = zeros(sumElem, 1);
diameter = zeros(sumElem, 1);

%% Loop over elements

for iel = 1:sumElem

    % Element vertices
    index = elem{iel};
    verts = node(index, :);
    nv = size(verts, 1);

    % Coordinates of the next vertices
    verts1 = verts([2:nv, 1], :);

    % Signed area components
    crossProd = verts(:,1).*verts1(:,2) ...
              - verts1(:,1).*verts(:,2);

    % Signed area
    signedArea = 0.5*sum(crossProd);
    if abs(signedArea) <= eps*max(1,max(abs(verts(:))))^2
        error('Degenerate polygon %d.',iel);
    end

    % Element area
    area(iel) = abs(signedArea);

    % Element centroid
    centroid(iel,1) = sum( ...
        (verts(:,1) + verts1(:,1)).*crossProd) ...
        /(6*signedArea);

    centroid(iel,2) = sum( ...
        (verts(:,2) + verts1(:,2)).*crossProd) ...
        /(6*signedArea);

    % Element diameter
    dx = bsxfun(@minus, verts(:,1), verts(:,1).');
    dy = bsxfun(@minus, verts(:,2), verts(:,2).');

    dist2 = dx.^2 + dy.^2;

    diameter(iel) = sqrt(max(dist2(:)));

end


elemGeom.centroid = centroid;
elemGeom.area     = area;
elemGeom.diameter = diameter;

end