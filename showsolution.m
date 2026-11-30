function h = showsolution(node, elem, u, options)
% SHOWSOLUTION displays nodal solutions on 2D polygonal meshes.
%
% INPUTS:
%   node    - N x 2 nodal coordinates
%   elem    - Element connectivity (cell or matrix)
%   u       - N x 1 nodal solution
%   options - Optional display settings
%
% OUTPUT:
%   h       - Patch graphics handle

%% 1. Default options

if nargin < 4 || isempty(options)
    options = struct();
end

default.edgecolor = [0.2, 0.2, 0.2];
default.FaceAlpha = 1.0;
default.LineWidth = 0.6;
default.showEdge  = true;
default.showNode  = false;
default.nodeLabel = false;
default.elemLabel = false;
default.showColorbar = true;
default.showAxis  = false;
default.fontSize  = 10;
default.nodeSize  = 12;
default.colormap  = 'parula';
default.view3D    = false;

names = fieldnames(default);

for i = 1:numel(names)
    name = names{i};
    if ~isfield(options,name)
        options.(name) = default.(name);
    end
end

%% 2. Check input data

if size(node,2) ~= 2
    error('Only two-dimensional meshes are supported.');
end

nNode = size(node,1);

if ~isvector(u) || numel(u) ~= nNode
    error('u must contain one scalar value per node.');
end

u = u(:);

%% 3. Element connectivity

if iscell(elem)

    elem = cellfun(@(v) v(:).',elem(:), ...
                  'UniformOutput',false);

    maxNV = max(cellfun(@numel,elem));

    faces = NaN(numel(elem),maxNV);

    for e = 1:numel(elem)
        faces(e,1:numel(elem{e})) = elem{e};
    end

else

    faces = double(elem);
    faces(faces == 0) = NaN;

end

nElem = size(faces,1);

%% 4. Create figure and axes

fig = figure( ...
    'NumberTitle','off', ...
    'Color','w', ...
    'Position',[200,150,1100,680]);

ax = axes( ...
    'Parent',fig, ...
    'Units','normalized', ...
    'Position',[0.05,0.08,0.68,0.84]);

hold(ax,'on');

%% 5. Plot nodal solution

h = patch( ...
    'Parent',ax, ...
    'Faces',faces, ...
    'Vertices',[node,zeros(nNode,1)], ...
    'FaceVertexCData',u, ...
    'FaceColor','interp', ...
    'EdgeColor',options.edgecolor, ...
    'FaceAlpha',options.FaceAlpha, ...
    'LineWidth',options.LineWidth);

colormap(ax,options.colormap);

cb = colorbar(ax);

set(cb,'Visible',onoff(options.showColorbar));

%% 6. Plot nodes

hNode = scatter3(ax, ...
    node(:,1),node(:,2),zeros(nNode,1), ...
    options.nodeSize,'k','filled');

set(hNode,'Visible',onoff(options.showNode));

%% 7. Node labels

hNodeLabel = gobjects(nNode,1);

for i = 1:nNode

    hNodeLabel(i) = text(ax, ...
        node(i,1),node(i,2),0, ...
        sprintf(' %d',i), ...
        'Color',[0.15,0.15,0.15], ...
        'FontSize',options.fontSize, ...
        'VerticalAlignment','bottom');

end

set(hNodeLabel,'Visible', ...
    onoff(options.nodeLabel));

%% 8. Element centroids and labels

centroid = zeros(nElem,2);
uElem = zeros(nElem,1);

hElemLabel = gobjects(nElem,1);

for e = 1:nElem

    index = faces(e,~isnan(faces(e,:)));
    verts = node(index,:);

    verts1 = verts([2:end,1],:);

    a = verts(:,1).*verts1(:,2) ...
      - verts1(:,1).*verts(:,2);

    signedArea = 0.5*sum(a);

    centroid(e,:) = sum( ...
        bsxfun(@times,verts+verts1,a),1) ...
        /(6*signedArea);

    uElem(e) = mean(u(index));

    hElemLabel(e) = text(ax, ...
        centroid(e,1),centroid(e,2),0, ...
        num2str(e), ...
        'Color',[0.15,0.15,0.15], ...
        'FontSize',options.fontSize, ...
        'HorizontalAlignment','center', ...
        'VerticalAlignment','middle');

end

set(hElemLabel,'Visible', ...
    onoff(options.elemLabel));

%% 9. Initial display settings

if ~options.showEdge
    set(h,'EdgeColor','none');
end

axis(ax,'equal');
axis(ax,'tight');
axis(ax,onoff(options.showAxis));

% title(ax,options.title);

view(ax,2);

%% 10. Create control panel

panel = uipanel( ...
    'Parent',fig, ...
    'Title','Display Options', ...
    'FontSize',11, ...
    'BackgroundColor',[0.96,0.96,0.96], ...
    'Units','normalized', ...
    'Position',[0.77,0.04,0.22,0.92]);

%% 11. Checkboxes

cbEdge = addCheckbox('Element edges', ...
    0.92,options.showEdge,@toggleEdges);

cbNode = addCheckbox('Show nodes', ...
    0.86,options.showNode, ...
    @(src,~) set(hNode,'Visible', ...
    onoff(src.Value)));

cbNodeLabel = addCheckbox('Node numbers', ...
    0.80,options.nodeLabel, ...
    @(src,~) set(hNodeLabel,'Visible', ...
    onoff(src.Value)));

cbElemLabel = addCheckbox('Element numbers', ...
    0.74,options.elemLabel, ...
    @(src,~) set(hElemLabel,'Visible', ...
    onoff(src.Value)));

cbColorbar = addCheckbox('Show colorbar', ...
    0.68,options.showColorbar, ...
    @(src,~) set(cb,'Visible', ...
    onoff(src.Value)));

cbAxis = addCheckbox('Show axes', ...
    0.62,options.showAxis, ...
    @(src,~) axis(ax,onoff(src.Value)));

cb3D = addCheckbox('3D surface view', ...
    0.56,options.view3D,@toggleView);

%% 12. Colormap selection

addText('Colormap',0.50);

mapNames = {'jet','parula','turbo', ...
            'hot','cool','gray','spring', ...
            'summer','autumn','winter'};

mapID = find(strcmp(mapNames, ...
             options.colormap),1);

if isempty(mapID)
    mapNames{end+1} = options.colormap;
    mapID = numel(mapNames);
end

popMap = uicontrol( ...
    'Parent',panel, ...
    'Style','popupmenu', ...
    'String',mapNames, ...
    'Value',mapID, ...
    'Units','normalized', ...
    'Position',[0.08,0.45,0.84,0.05], ...
    'Callback',@changeColormap);

%% 13. Transparency slider

txtAlpha = addText( ...
    sprintf('Opacity: %.2f',options.FaceAlpha), ...
    0.39);

slAlpha = uicontrol( ...
    'Parent',panel, ...
    'Style','slider', ...
    'Units','normalized', ...
    'Position',[0.08,0.35,0.84,0.04], ...
    'Min',0,'Max',1, ...
    'Value',options.FaceAlpha, ...
    'Callback',@changeAlpha);

%% 14. Line width slider

txtWidth = addText( ...
    sprintf('Line width: %.2f',options.LineWidth), ...
    0.29);

slWidth = uicontrol( ...
    'Parent',panel, ...
    'Style','slider', ...
    'Units','normalized', ...
    'Position',[0.08,0.25,0.84,0.04], ...
    'Min',0.1, ...
    'Max',max(3,options.LineWidth), ...
    'Value',options.LineWidth, ...
    'Callback',@changeWidth);

%% 15. Solution information

addText(sprintf('Min: %.4e',min(u)),0.19);
addText(sprintf('Max: %.4e',max(u)),0.15);

%% 16. Reset and export buttons

uicontrol( ...
    'Parent',panel, ...
    'Style','pushbutton', ...
    'String','Reset Display', ...
    'Units','normalized', ...
    'Position',[0.08,0.075,0.84,0.06], ...
    'Callback',@resetDisplay);

uicontrol( ...
    'Parent',panel, ...
    'Style','pushbutton', ...
    'String','Export Figure', ...
    'Units','normalized', ...
    'Position',[0.08,0.005,0.84,0.06], ...
    'Callback',@exportSolution);

%% Apply initial view

toggleView(cb3D,[]);

%% =====================================================
% Nested functions
% ======================================================

    function str = onoff(value)

        if value
            str = 'on';
        else
            str = 'off';
        end

    end

    function obj = addCheckbox(label,y,value,callback)

        obj = uicontrol( ...
            'Parent',panel, ...
            'Style','checkbox', ...
            'String',label, ...
            'Units','normalized', ...
            'Position',[0.06,y,0.90,0.055], ...
            'Value',value, ...
            'FontSize',10, ...
            'BackgroundColor',[0.96,0.96,0.96], ...
            'Callback',callback);

    end

    function obj = addText(label,y)

        obj = uicontrol( ...
            'Parent',panel, ...
            'Style','text', ...
            'String',label, ...
            'Units','normalized', ...
            'Position',[0.08,y,0.84,0.04], ...
            'HorizontalAlignment','left', ...
            'FontSize',10, ...
            'BackgroundColor',[0.96,0.96,0.96]);

    end

    function toggleEdges(src,~)

        if src.Value
            set(h,'EdgeColor',options.edgecolor);
        else
            set(h,'EdgeColor','none');
        end

    end

    function toggleView(src,~)

        if src.Value

            z = u;
            ze = uElem;
            view(ax,3);

        else

            z = zeros(nNode,1);
            ze = zeros(nElem,1);
            view(ax,2);

        end

        set(h,'Vertices',[node,z]);
        set(hNode,'ZData',z);

        for k = 1:nNode
            set(hNodeLabel(k),'Position', ...
                [node(k,:),z(k)]);
        end

        for k = 1:nElem
            set(hElemLabel(k),'Position', ...
                [centroid(k,:),ze(k)]);
        end

        if src.Value
            axis(ax,'normal');
        else
            axis(ax,'equal');
        end

        axis(ax,'tight');

    end

    function changeColormap(src,~)

        colormap(ax,mapNames{src.Value});

    end

    function changeAlpha(src,~)

        set(h,'FaceAlpha',src.Value);

        set(txtAlpha,'String', ...
            sprintf('Opacity: %.2f',src.Value));

    end

    function changeWidth(src,~)

        set(h,'LineWidth',src.Value);

        set(txtWidth,'String', ...
            sprintf('Line width: %.2f',src.Value));

    end

    function resetDisplay(~,~)

        set(cbEdge,'Value',options.showEdge);
        set(cbNode,'Value',options.showNode);
        set(cbNodeLabel,'Value',options.nodeLabel);
        set(cbElemLabel,'Value',options.elemLabel);
        set(cbColorbar,'Value',options.showColorbar);
        set(cbAxis,'Value',options.showAxis);
        set(cb3D,'Value',options.view3D);

        set(popMap,'Value',mapID);
        set(slAlpha,'Value',options.FaceAlpha);
        set(slWidth,'Value',options.LineWidth);

        toggleEdges(cbEdge,[]);

        set(hNode,'Visible', ...
            onoff(options.showNode));

        set(hNodeLabel,'Visible', ...
            onoff(options.nodeLabel));

        set(hElemLabel,'Visible', ...
            onoff(options.elemLabel));

        set(cb,'Visible', ...
            onoff(options.showColorbar));

        axis(ax,onoff(options.showAxis));

        changeColormap(popMap,[]);
        changeAlpha(slAlpha,[]);
        changeWidth(slWidth,[]);
        toggleView(cb3D,[]);

    end

    function exportSolution(~,~)

        [file,path] = uiputfile( ...
            {'*.png','PNG Image (*.png)'; ...
             '*.pdf','PDF Vector Image (*.pdf)'; ...
             '*.eps','EPS Vector Image (*.eps)'; ...
             '*.jpg','JPEG Image (*.jpg)'; ...
             '*.tif','TIFF Image (*.tif)'}, ...
             'Export Solution','VEM_solution.png');

        if isequal(file,0)
            return;
        end

        filename = fullfile(path,file);
        [~,~,ext] = fileparts(filename);

        switch lower(ext)

            case {'.pdf','.eps'}

                exportgraphics(ax,filename, ...
                    'ContentType','vector', ...
                    'BackgroundColor','white');

            otherwise

                exportgraphics(ax,filename, ...
                    'Resolution',600, ...
                    'BackgroundColor','white');

        end

    end

end
