function [S2,dS2_dE]=neo_hooke(C,para)
% Evaluate compressible neo-Hookean second Piola stress and material tangent.


mu=para(1); lambda=para(2);

invC=m_2_v9(inv(v9_2_m(C)));
detC=det(v9_2_m(C)); J=sqrt(detC);


ident=[1 1 1 0 0 0 0 0 0]';

S2=mu*(ident-invC)+lambda*log(J)*invC;


dS2_dE=lambda*invC*invC'+2*(mu-lambda*log(J))*(0.5*( f9_open_u_9(invC,invC)+f9_open_l_9(invC,invC) ));

