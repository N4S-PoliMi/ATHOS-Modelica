within ;
package ATHOS
  "ATHOS v1.1: multi-fidelity object-oriented library for liquid-metal heat pipes in space nuclear systems"

  package UsersGuide "User's Guide"
    extends Modelica.Icons.Information;

    class Overview "Overview of the library"
      extends Modelica.Icons.Information;
      annotation (preferredView="info", Documentation(info="<html>
<p>ATHOS is a multi-fidelity Modelica library for liquid-metal (sodium, potassium) heat pipes in space nuclear
systems [ATHOS]. Its heat pipes share one geometry and axial mesh (BaseClasses.PartialGeometry), one wick record, the
same solid-material options and the same distributed thermal ports on the outer surface, so that a bench changes the
fidelity of the heat pipe by redeclaring one component. In the resistance network the axial mesh only distributes the
radial resistances and the ports around a single isothermal vapour node.</p>
<h4>Fidelity levels</h4>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Component</th><th>Vapour</th><th>Wall and liquid</th><th>Frozen startup</th><th>Limits resolved</th></tr>
<tr><td><a href=\"modelica://ATHOS.Components.ResistanceNetwork.HeatPipeResistanceNetwork\">HeatPipeResistanceNetwork</a></td>
    <td>one isothermal node</td><td>steady radial resistances</td><td>no</td><td>none (all analytic)</td></tr>
<tr><td><a href=\"modelica://ATHOS.Components.Conduction.HeatPipeConduction2D\">HeatPipeConduction2D</a></td>
    <td>effective conductor (Dusty-Gas Model) capped by the sonic limit</td><td>2D conduction with melting</td><td>yes</td>
    <td>sonic (cap); others analytic</td></tr>
<tr><td><a href=\"modelica://ATHOS.Components.VaporSaturated2Eqs.HeatPipe2Eqs\">HeatPipe2Eqs</a></td>
    <td>saturated 1D: mass, momentum</td><td>2D conduction (LCVF)</td><td><code>startup = true</code></td>
    <td>capillary, sonic, entrainment</td></tr>
<tr><td><a href=\"modelica://ATHOS.Components.HighFidelity3Eqs.HeatPipe3Eqs\">HeatPipe3Eqs</a></td>
    <td>compressible 1D: mass, momentum, energy</td><td>2D conduction (LCVF)</td><td><code>startup = true</code></td>
    <td>capillary, sonic, entrainment</td></tr>
</table>
<p>The liquid-conduction, vapour-flow (LCVF) models follow Sockeye [H]; the conduction-based model follows [Y22], [Y25]; the frozen startup of the LCVF models uses the Knudsen-driven moving wall of [H] Sec. 2.2.</p>
<h4>Packages</h4>
<ul>
<li><a href=\"modelica://ATHOS.Media\">Media</a>: properties of sodium, potassium and of the solid wall materials;</li>
<li><a href=\"modelica://ATHOS.Wicks\">Wicks</a>: wick record and capillary, hydraulic and conduction closures;</li>
<li><a href=\"modelica://ATHOS.OperatingLimits\">OperatingLimits</a>: analytic estimates of every limit, local Mach and
Weber indicators, the limit monitor of the components;</li>
<li><a href=\"modelica://ATHOS.Components\">Components</a>: the heat pipes and their parts;</li>
<li><a href=\"modelica://ATHOS.Auxiliary\">Auxiliary</a>: hollow cylinders (heaters, shields, claddings) and radiation;</li>
<li><a href=\"modelica://ATHOS.ValidationTests\">ValidationTests</a>: benches against experiments and references.</li>
</ul>
<h4>Getting started</h4>
<p>Open a validation test, e.g. <a href=\"modelica://ATHOS.ValidationTests.VaporSaturated2Eqs.Ivanovskii_2Eqs\">ValidationTests.VaporSaturated2Eqs.Ivanovskii_2Eqs</a>,
and simulate it with the experiment settings stored in the model. To use a heat pipe in a new model: choose the
component, set the geometry (<code>Dwick_i</code>, <code>Dwick_o</code>, <code>Dclad_i</code>, <code>Dclad_o</code>,
<code>Lev</code>, <code>Lad</code>, <code>Lcon</code>), the axial mesh (<code>n_ev</code>, <code>n_ad</code>,
<code>n_con</code>), the working fluid (<code>Medium</code>), the wick record (<code>wick</code>) and the operating
temperature scale <code>Top</code>; then connect the heat sources and sinks to the vector ports
<code>EvaporatorPort</code>, <code>AdiabaticPort</code> and <code>CondenserPort</code>.</p>
</html>"));
    end Overview;

    class Conventions "Conventions"
      extends Modelica.Icons.Information;
      annotation (preferredView="info", Documentation(info="<html>
<h4>Units</h4>
<p>SI units throughout (<code>Modelica.Units.SI</code>); temperatures are displayed in K.</p>
<h4>Geometry and mesh</h4>
<ul>
<li>The axial coordinate x starts at the evaporator end cap and points towards the condenser.</li>
<li>Cell-centred finite volumes: <code>n_ev</code>, <code>n_ad</code>, <code>n_con</code> cells, uniform in each
section (<code>n</code> in total, index j = 1 at the evaporator end cap). Face j lies between cells j-1 and j; faces 1
and n+1 are the end caps.</li>
<li>The radial mesh of the 2D wall is zoned, with faces on the material interfaces (wick, liquid annulus, cladding).</li>
<li><code>g_x</code> is the component of the gravitational acceleration along +x: it is negative when the evaporator
is below the condenser (gravity assists the liquid return).</li>
</ul>
<h4>Thermal ports</h4>
<ul>
<li><code>EvaporatorPort[n_ev]</code>, <code>AdiabaticPort[n_ad]</code>, <code>CondenserPort[n_con]</code>: one heat port
per axial cell on the OUTER surface of the pipe; the port temperature is the surface temperature.</li>
<li>Heat flow positive INTO the heat pipe (Modelica convention); a condenser port that rejects heat has a negative
Q_flow. Unconnected ports are adiabatic.</li>
<li>The ports carry the total heat of <code>n_HP</code> identical heat pipes in parallel.</li>
<li>Every heat pipe reports <code>Q_flow_in</code> = sum(EvaporatorPort.Q_flow) and <code>Q_flow_out</code> =
sum(CondenserPort.Q_flow), with the same sign as the ports and for all <code>n_HP</code> pipes: in normal operation
Q_flow_in &gt; 0 and Q_flow_out &lt; 0.</li>
</ul>
<h4>Initialization</h4>
<p><code>steadyState_init = true</code>: start from the steady state (<code>T_start</code> is the initial guess);
<code>false</code>: uniform start at <code>T_start</code>. With a prescribed heat flux at both ends the steady problem
has no unique temperature level: use the steady initialization only when a boundary condition fixes it. The parameter
<code>Top</code> is the scale of the start and nominal attributes.</p>
<h4>Naming</h4>
<ul>
<li>Property functions of the working fluids end in <code>_fun</code> and clamp their temperature to the validity
interval of the package.</li>
<li><code>Partial*</code> classes are partial; <code>*2Eqs</code> and <code>*3Eqs</code> refer to the 2-equation
(saturated) and 3-equation (compressible) vapour models.</li>
<li>In the comments of the code the references are cited by the keys of
<a href=\"modelica://ATHOS.UsersGuide.References\">References</a>, e.g. [H] Eq. 19 or [HT-3222] (HTPIPE, FORTRAN label).</li>
</ul>
<h4>Smoothness</h4>
<p>Functions entering differentiated equations carry <code>smoothOrder=1</code>; table-based functions are only
continuous and are documented as such. Most switches of the heat pipes are smooth ramps or are evaluated inside
functions, so that they generate no state events; the hysteresis of the moving wall (<code>wallSwitching =
Hysteresis</code>, startup only) generates one event per switch.</p>
</html>"));
    end Conventions;

    class ReleaseNotes "Release notes"
      extends Modelica.Icons.Information;
      annotation (preferredView="info", Documentation(info="<html>
<ul>
<li><b>1.1.0, 2026-12-02</b>: </li>
<li><ul>
<li><b>Wicks</b>: new subpackage with the wick record <span style=\"font-family: Courier New;\">WickGeometry</span> shared by all the heat pipes, four wick types (wrapped screen, screen with liquid annulus, screen-covered grooves, open grooves) and the closures of effective pore radius, permeability, effective conductivity and liquid pressure distribution.</li>
<li><b>OperatingLimits</b>: new subpackage with the analytic limits (capillary, sonic, entrainment, boiling, viscous), the local Mach and Weber indicators and a limit monitor included in every heat pipe.</li>
<li><b>Higher-order numerics</b>: second-order MUSCL reconstruction on a non-uniform mesh with the van Albada limiter and ghost cells at the end caps; HLL (2-equation) and HLLC (3-equation) numerical fluxes by default, LLF as an alternative.</li>
<li><b>High-fidelity heat pipes split into blocks</b>: HeatPipe2Eqs and HeatPipe3Eqs are assembled from Parts.WickConduction2D, Parts.VaporCore2Eqs or Parts.VaporCore3Eqs and the limit monitor, with the heat ports on the outer surface.</li>
<li><b>Frozen startup</b> (<span style=\"font-family: Courier New;\">startup = true</span>): the vapour cells open and close with the local Knudsen number, with a moving wall between the continuum and the rarefied region.</li>
<li><b>Condenser pool</b> (<span style=\"font-family: Courier New;\">poolModel = true</span>): the working fluid in excess of the wick inventory closes the condenser end of the vapour core ([H] Sec. 2.7).</li>
<li><b>Validation</b>: two new tests of the SAFE-30 frozen-startup transient, SAFE30_Startup_2Eqs and SAFE30_Startup_3Eqs, also run with the condenser pool (SAFE30_Startup_Pool_2Eqs, SAFE30_Startup_Pool_3Eqs).</li>
</ul></li>
<li><b>1.0</b>: ATHOS as described in the reference paper [ATHOS].</li>
</ul>
</html>"));
    end ReleaseNotes;

    class References "References"
      extends Modelica.Icons.Information;
      annotation (preferredView="info", Documentation(info="<html>
<p>References cited in the documentation and in the code of the library, by key. The keys of the form [HT-nnnn] refer to the FORTRAN labels of HTPIPE [HT].</p>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[ATHOS]</td>
    <td valign=\"top\">L. Tutolo, R. Boccelli, S. Lorenzi, <em>A Multi-Fidelity Object-Oriented Modelica Library for Liquid-Metal Heat Pipes in Space Nuclear Systems</em>, Nuclear Engineering and Design, submitted (under review).</td></tr>
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
<tr><td valign=\"top\">[SKT]</td>
    <td valign=\"top\">J.E. Hansel, R.A. Berry, D. Andrs, R.C. Martineau, <em>Sockeye Theory Manual</em>, INL/EXT-19-54395, Idaho National Laboratory, 2020.</td></tr>
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
<tr><td valign=\"top\">[C]</td>
    <td valign=\"top\">S.W. Chi, <em>Heat Pipe Theory and Practice: A Sourcebook</em>, Hemisphere, Washington, 1976.</td></tr>
<tr><td valign=\"top\">[R]</td>
    <td valign=\"top\">D.A. Reay, P.A. Kew, R.J. McGlen, <em>Heat Pipes: Theory, Design and Applications</em>, 6th ed., Butterworth-Heinemann, Oxford, 2014.</td></tr>
<tr><td valign=\"top\">[F]</td>
    <td valign=\"top\">A. Faghri, <em>Heat Pipe Science and Technology</em>, 2nd ed., Global Digital Press, 2016.</td></tr>
<tr><td valign=\"top\">[P94]</td>
    <td valign=\"top\">G.P. Peterson, <em>An Introduction to Heat Pipes: Modeling, Testing, and Applications</em>, Wiley, New York, 1994.</td></tr>
<tr><td valign=\"top\">[HT]</td>
    <td valign=\"top\">F.C. Prenger Jr., <em>Heat Pipe Computer Program (HTPIPE) User's Manual</em>, LA-8101-M, Los Alamos Scientific Laboratory, 1979 (cited by FORTRAN label, e.g. [HT-3222]).</td></tr>
<tr><td valign=\"top\">[G]</td>
    <td valign=\"top\">D.P. Guillen, C.G. Turner, <em>Assessment of Screen-Covered Grooved Sodium Heat Pipes for Microreactor Applications</em>, Nuclear Technology 208(8) (2022) 1301-1310. <a href=\"https://doi.org/10.1080/00295450.2021.1977085\">doi:10.1080/00295450.2021.1977085</a></td></tr>
<tr><td valign=\"top\">[SL]</td>
    <td valign=\"top\">R.K. Shah, A.L. London, <em>Laminar Flow Forced Convection in Ducts</em>, Advances in Heat Transfer, Supplement 1, Academic Press, New York, 1978.</td></tr>
<tr><td valign=\"top\">[B]</td>
    <td valign=\"top\">R.A. Berry, R. Saurel, O. Le Metayer, <em>The Discrete Equation Method (DEM) for Fully Compressible, Two-Phase Flows in Ducts of Spatially Varying Cross-Section</em>, Nuclear Engineering and Design 240(11) (2010) 3797-3818. <a href=\"https://doi.org/10.1016/j.nucengdes.2010.08.003\">doi:10.1016/j.nucengdes.2010.08.003</a></td></tr>
<tr><td valign=\"top\">[CF]</td>
    <td valign=\"top\">Y. Cao, A. Faghri, <em>A numerical analysis of high-temperature heat pipe startup from the frozen state</em>, Journal of Heat Transfer 115(1) (1993) 247-254. <a href=\"https://doi.org/10.1115/1.2910657\">doi:10.1115/1.2910657</a></td></tr>
<tr><td valign=\"top\">[Sv]</td>
    <td valign=\"top\">R.A. Svehla, <em>Estimated Viscosities and Thermal Conductivities of Gases at High Temperatures</em>, NASA TR R-132, 1962.</td></tr>
<tr><td valign=\"top\">[LV]</td>
    <td valign=\"top\">R.J. LeVeque, <em>Finite Volume Methods for Hyperbolic Problems</em>, Cambridge University Press, 2002. <a href=\"https://doi.org/10.1017/CBO9780511791253\">doi:10.1017/CBO9780511791253</a></td></tr>
<tr><td valign=\"top\">[T]</td>
    <td valign=\"top\">E.F. Toro, <em>Riemann Solvers and Numerical Methods for Fluid Dynamics: A Practical Introduction</em>, 3rd ed., Springer, Berlin, 2009.</td></tr>
<tr><td valign=\"top\">[FL]</td>
    <td valign=\"top\">J.K. Fink, L. Leibowitz, <em>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</em>, ANL/RE-95/2, Argonne National Laboratory, 1995.</td></tr>
<tr><td valign=\"top\">[NaK]</td>
    <td valign=\"top\">O.J. Foust (Ed.), <em>Sodium-NaK Engineering Handbook, Vol. I: Sodium Chemistry and Physical Properties</em>, Gordon and Breach, New York, 1972.</td></tr>
<tr><td valign=\"top\">[E66]</td>
    <td valign=\"top\">C.T. Ewing, J.P. Stone, J.R. Spann, R.R. Miller, <em>High-Temperature Properties of Potassium</em>, Journal of Chemical and Engineering Data 11(4) (1966) 460-468. <a href=\"https://doi.org/10.1021/je60031a004\">doi:10.1021/je60031a004</a></td></tr>
<tr><td valign=\"top\">[ARIES]</td>
    <td valign=\"top\">UCSD/ARIES material properties archive, TZM table, <a href=\"https://qedfusion.org/LIB/PROPS/PANOS/moa.html\">https://qedfusion.org/LIB/PROPS/PANOS/moa.html</a>.</td></tr>
<tr><td valign=\"top\">[Y22]</td>
    <td valign=\"top\">J. Yoo, M. Song, S. Qin, P. Sabharwall, <em>A conduction-based heat-pipe model for analyzing the entire process of liquid-metal heat-pipe startup</em>, NURETH-19, 2022, INL/CON-21-63594.</td></tr>
<tr><td valign=\"top\">[Y25]</td>
    <td valign=\"top\">J. Yoo, M. Song, S. Qin, <em>Development of a conduction-based model for analyzing frozen startup of alkali-metal heat pipes</em>, Applied Thermal Engineering 278 (2025) 127475. <a href=\"https://doi.org/10.1016/j.applthermaleng.2025.127475\">doi:10.1016/j.applthermaleng.2025.127475</a></td></tr>
<tr><td valign=\"top\">[Hs]</td>
    <td valign=\"top\">J.S. Hsiao, <em>An efficient algorithm for finite-difference analyses of heat transfer with melting and solidification</em>, Numerical Heat Transfer 8(6) (1985) 653-666. <a href=\"https://doi.org/10.1080/01495728508961877\">doi:10.1080/01495728508961877</a></td></tr>
<tr><td valign=\"top\">[Iv]</td>
    <td valign=\"top\">M.N. Ivanovskii, V.P. Sorokin, I.V. Yagodkin, <em>The Physical Principles of Heat Pipes</em>, Clarendon Press, Oxford, 1982.</td></tr>
<tr><td valign=\"top\">[VD]</td>
    <td valign=\"top\">M.K. Van Dyke, J.J. Martin, M.G. Houts, <em>Overview of Non-nuclear Testing of the Safe, Affordable 30-kW Fission Engine, Including End-to-End Demonstrator Testing</em>, NASA/TM-2003-212930, 2003.</td></tr>
<tr><td valign=\"top\">[St]</td>
    <td valign=\"top\">J.W. Sterbentz, J.E. Werner, A.J. Hummel, J.C. Kennedy, R.C. O'Brien, A.M. Dion, R.N. Wright, K.P. Ananth, <em>Preliminary Assessment of Two Alternative Core Design Concepts for the Special Purpose Reactor</em>, Idaho National Laboratory, 2017. <a href=\"https://doi.org/10.2172/1413987\">doi:10.2172/1413987</a></td></tr>
<tr><td valign=\"top\">[Po]</td>
    <td valign=\"top\">R. Ponnappan, <em>Studies on the startup transients and performance of a gas loaded sodium heat pipe</em>, Universal Energy Systems Inc., Dayton, OH, 1989.</td></tr>
<tr><td valign=\"top\">[J]</td>
    <td valign=\"top\">J.H. Jang, <em>A Study of Start-Up Characteristics of a Potassium Heat Pipe from the Frozen State</em>, NASA, 1992.</td></tr>
<tr><td valign=\"top\">[BAM]</td>
    <td valign=\"top\">M. Berger, M.J. Aftosmis, S.M. Murman, <em>Analysis of slope limiters on irregular grids</em>, NASA Technical Reports Server 20050182793, 2005.</td></tr>
<tr><td valign=\"top\">[D]</td>
    <td valign=\"top\">S.F. Davis, <em>Simplified second-order Godunov-type methods</em>, SIAM Journal on Scientific and Statistical Computing 9 (1988) 445.</td></tr>
<tr><td valign=\"top\">[FS]</td>
    <td valign=\"top\">D. Furfaro, R. Saurel, <em>A simple HLLC-type Riemann solver for compressible non-equilibrium two-phase flows</em>, Computers &amp; Fluids 111 (2015) 159-178. <a href=\"https://doi.org/10.1016/j.compfluid.2015.01.016\">doi:10.1016/j.compfluid.2015.01.016</a></td></tr>
<tr><td valign=\"top\">[HLL]</td>
    <td valign=\"top\">A. Harten, P.D. Lax, B. van Leer, <em>On upstream differencing and Godunov-type schemes for hyperbolic conservation laws</em>, SIAM Review 25(1) (1983) 35-61. <a href=\"https://doi.org/10.1137/1025002\">doi:10.1137/1025002</a></td></tr>
<tr><td valign=\"top\">[TSS]</td>
    <td valign=\"top\">E.F. Toro, M. Spruce, W. Speares, <em>Restoration of the contact surface in the HLL-Riemann solver</em>, Shock Waves 4 (1994) 25-34.</td></tr>
<tr><td valign=\"top\">[V]</td>
    <td valign=\"top\">V. Venkatakrishnan, <em>Convergence to steady state solutions of the Euler equations on unstructured grids with limiters</em>, Journal of Computational Physics 118 (1995) 120-130. <a href=\"https://doi.org/10.1006/jcph.1995.1084\">doi:10.1006/jcph.1995.1084</a></td></tr>
<tr><td valign=\"top\">[vA]</td>
    <td valign=\"top\">G.D. van Albada, B. van Leer, W.W. Roberts Jr., <em>A comparative study of computational methods in cosmic gas dynamics</em>, Astronomy and Astrophysics 108 (1982) 76-84.</td></tr>
</table>
</html>"));
    end References;

    class Contact "Contact"
      extends Modelica.Icons.Information;
      annotation (preferredView="info", Documentation(info="<html>
<p>Lorenzo Tutolo, Riccardo Boccelli, Stefano Lorenzi<br>
Politecnico di Milano, Department of Energy, Nuclear Reactors Group<br>
Milano, Italy</p>
<p>Please cite [ATHOS] when you use the library or results obtained with it.</p><h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[ATHOS]</td>
    <td valign=\"top\">L. Tutolo, R. Boccelli, S. Lorenzi, <em>A Multi-Fidelity Object-Oriented Modelica Library for Liquid-Metal Heat Pipes in Space Nuclear Systems</em>, Nuclear Engineering and Design, submitted (under review).</td></tr>
</table>
</html>"));
    end Contact;

    class License "License"
      extends Modelica.Icons.Information;
      annotation (preferredView="info", Documentation(info="<html>
<p>ATHOS is distributed under the following license (file LICENSE of the repository).</p>
<pre>
Revised BSD 3-Clause License

Copyright (c) 2026, Politecnico di Milano

Redistribution and use in source and binary forms, with or without
modification, are permitted provided that the following conditions are met:

1. Redistributions of source code must retain the above copyright notice, this
   list of conditions and the following disclaimer.

2. Redistributions in binary form must reproduce the above copyright notice,
   this list of conditions and the following disclaimer in the documentation
   and/or other materials provided with the distribution.

3. Neither the name of the copyright holder nor the names of its
   contributors may be used to endorse or promote products derived from
   this software without specific prior written permission.

THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS \"AS IS\"
AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO, THE
IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR PURPOSE ARE
DISCLAIMED. IN NO EVENT SHALL THE COPYRIGHT HOLDER OR CONTRIBUTORS BE LIABLE
FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR CONSEQUENTIAL
DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF SUBSTITUTE GOODS OR
SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS INTERRUPTION) HOWEVER
CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN CONTRACT, STRICT LIABILITY,
OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE) ARISING IN ANY WAY OUT OF THE USE
OF THIS SOFTWARE, EVEN IF ADVISED OF THE POSSIBILITY OF SUCH DAMAGE.

You are under no obligation whatsoever to provide any bug fixes, patches, or
upgrades to the features, functionality or performance of the source code
(\"Enhancements\") to anyone; however, if you choose to make your Enhancements
available either publicly, or directly to Politecnico di Milano, without
imposing a separate written license agreement for such Enhancements, then you
hereby grant this same current license.
</pre>
</html>"));
    end License;

    annotation (preferredView="info", DocumentationClass=true, Documentation(info="<html>
<p>User's Guide of the ATHOS library:</p>
<ul>
<li><a href=\"modelica://ATHOS.UsersGuide.Overview\">Overview</a>: fidelity levels, packages, getting started;</li>
<li><a href=\"modelica://ATHOS.UsersGuide.Conventions\">Conventions</a>: units, mesh, ports, initialization, naming;</li>
<li><a href=\"modelica://ATHOS.UsersGuide.ReleaseNotes\">Release notes</a>;</li>
<li><a href=\"modelica://ATHOS.UsersGuide.References\">References</a>;</li>
<li><a href=\"modelica://ATHOS.UsersGuide.Contact\">Contact</a>;</li>
<li><a href=\"modelica://ATHOS.UsersGuide.License\">License</a>.</li>
</ul>
</html>"));
  end UsersGuide;


  // --- Media ---
  package Media
    "Thermophysical properties of the working fluids and of the solid materials"

    import Modelica.Units.SI;

    package Sodium
      "Sodium: liquid and saturated-vapour properties ([FL])"

       extends Modelica.Icons.VariantsPackage;

      // Sodium constant properties
        constant SI.MolarMass Mg = 22.989e-3
          "Molar mass of monatomic sodium vapour (used in the frozen sound speed and in the kinetic-theory
     interfacial coefficient)";
        constant SI.MolarHeatCapacity R = Modelica.Constants.R "Universal gas constant";
        constant SI.SpecificHeatCapacity Rg = R/Mg "Specific gas constant of monatomic sodium vapour, R/Mg";
        constant Real Na(unit="1/mol") = 6.022e23 "Avogadro number";
        constant SI.Mass m = Mg/Na "Mass of one sodium atom, Mg/Na";
        constant Real gamma = 1.667 "Ratio of specific heats of the monatomic ideal gas (5/3), frozen sound speed only";
        constant SI.ThermalConductivity k_solid = 142 "Thermal conductivity of solid sodium";
        constant SI.Density rho_solid = 970 "Density of solid sodium";
        constant SI.Temperature Tm = 371 "Melting temperature; lower clamp of every property function";
        constant SI.SpecificHeatCapacity c_solid = 1230 "Specific heat capacity of solid sodium";
        constant SI.SpecificEnthalpy H_fus = 1.13e5 "Latent heat of fusion";

    function LiquidDensity_fun
      "Density of saturated liquid sodium"
      extends Modelica.Icons.Function;
      input SI.Temperature T_in "Temperature";
      output SI.Density rho_l "Liquid density";
    protected SI.Temperature T "Temperature clamped to [Tm, 1500 K]";
    algorithm

      T :=max(Tm, min(T_in, 1500));
      rho_l := 219 + 275.32*(1- T/2503.7) + 511.58*(1- T/2503.7)^0.5;

      annotation(smoothOrder=1,
        Documentation(info="<html>
<p>Returns the density of saturated liquid sodium [FL]:</p>
<blockquote><pre>
rho_l = 219 + 275.32 (1 - T/T_c) + 511.58 (1 - T/T_c)^0.5   [kg/m3],   T_c = 2503.7 K
</pre></blockquote>
<p>The temperature is clamped to [T<sub>m</sub> = 371 K, 1500 K] before evaluation: outside this interval the function returns the value at the nearest end and its derivative is zero.</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[FL]</td>
    <td valign=\"top\">J.K. Fink, L. Leibowitz, <em>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</em>, ANL/RE-95/2, Argonne National Laboratory, 1995.</td></tr>
</table>
</html>"));
    end LiquidDensity_fun;

    function VaporDensity_fun
      "Density of saturated sodium vapour (Clapeyron equation)"
      extends Modelica.Icons.Function;
    input SI.Temperature T_in "Temperature";
    output SI.Density rho_v "Saturated vapour density";

    protected SI.Temperature Tc = 2503.7 "Critical temperature";
    protected SI.Density rho_l "Saturated liquid density";
    protected SI.SpecificEnthalpy delta_h_v "Latent heat of vaporization";
    protected Real a=11.9463 "Coefficient of ln(p_sat/MPa) = a + b/T + c ln(T)";
    protected Real b=-12633.73 "Coefficient of ln(p_sat/MPa) = a + b/T + c ln(T), in K";
    protected Real c=-0.4672 "Coefficient of ln(p_sat/MPa) = a + b/T + c ln(T)";
    protected SI.DerPressureByTemperature gamma_sigma "Slope of the saturation curve dp_sat/dT";
    protected SI.Temperature T "Temperature clamped to [Tm, 1500 K]";

    algorithm

      T :=max(Tm, min(T_in, 1500));

      rho_l := LiquidDensity_fun(T);

      delta_h_v := (393.37 * (1 - T/Tc) + 4398.6 * (1 - T/Tc)^0.29302) * 1000;
      gamma_sigma := (-b/(T^2) + c/T)*exp(a + b/T + c*log(T))*10^6;
      rho_v := (delta_h_v/(T*gamma_sigma) + (1/rho_l))^(-1);

      annotation(smoothOrder=1,
        Documentation(info="<html>
<p>Returns the density of saturated sodium vapour from the Clapeyron equation,</p>
<blockquote><pre>
1/rho_v = dh_lv/(T dp_sat/dT) + 1/rho_l
</pre></blockquote>
<p>with the latent heat of vaporization of [FL],</p>
<blockquote><pre>
dh_lv = 393.37 (1 - T/T_c) + 4398.6 (1 - T/T_c)^0.29302   [kJ/kg],   T_c = 2503.7 K
</pre></blockquote>
<p>the slope of the saturation curve obtained analytically from
<a href=\"modelica://ATHOS.Media.Sodium.SaturationPressure_fun\">SaturationPressure_fun</a> and the liquid density of
<a href=\"modelica://ATHOS.Media.Sodium.LiquidDensity_fun\">LiquidDensity_fun</a>.</p>
<p>The temperature is clamped to [T<sub>m</sub> = 371 K, 1500 K] before evaluation: outside this interval the function returns the value at the nearest end and its derivative is zero.</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[FL]</td>
    <td valign=\"top\">J.K. Fink, L. Leibowitz, <em>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</em>, ANL/RE-95/2, Argonne National Laboratory, 1995.</td></tr>
</table>
</html>"));
    end VaporDensity_fun;

    function LiquidEnthalpy_fun
      "Specific enthalpy of saturated liquid sodium"
      extends Modelica.Icons.Function;

      input SI.Temperature T_in "Temperature";
      output SI.SpecificEnthalpy h_l "Liquid specific enthalpy";

    protected SI.Temperature T "Temperature clamped to [Tm, 1500 K]";

    algorithm

      T := max(Tm, min(1500, T_in));

      h_l := (-365.77 + 1.6582*T - 4.2395e-4*T^2 + 1.4847e-7*T^3 + 2992.6/T) * 1000;

      annotation(smoothOrder=1,
        Documentation(info="<html>
<p>Returns the specific enthalpy of saturated liquid sodium [FL]:</p>
<blockquote><pre>
h_l = -365.77 + 1.6582 T - 4.2395e-4 T^2 + 1.4847e-7 T^3 + 2992.6/T   [kJ/kg]
</pre></blockquote>
<p>The temperature is clamped to [T<sub>m</sub> = 371 K, 1500 K] before evaluation: outside this interval the function returns the value at the nearest end and its derivative is zero.</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[FL]</td>
    <td valign=\"top\">J.K. Fink, L. Leibowitz, <em>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</em>, ANL/RE-95/2, Argonne National Laboratory, 1995.</td></tr>
</table>
</html>"));
    end LiquidEnthalpy_fun;

    function VaporEnthalpy_fun
      "Specific enthalpy of saturated sodium vapour"
      extends Modelica.Icons.Function;

      input SI.Temperature T_in "Temperature";
      output SI.SpecificEnthalpy h_v "Saturated vapour specific enthalpy";

    protected
      SI.Temperature T "Temperature clamped to [Tm, 1500 K]";
      SI.SpecificEnthalpy h_l "Saturated liquid specific enthalpy";
      SI.SpecificEnthalpy delta_h_v "Latent heat of vaporization";
      parameter SI.Temperature Tc = 2503.7 "Critical temperature";

    algorithm

      T :=max(Tm, min(T_in, 1500));

      h_l := LiquidEnthalpy_fun(T);

      delta_h_v := (393.37 * (1 - T/Tc) + 4398.6 * (1 - T/Tc)^0.29302) * 1000;
      h_v := h_l + delta_h_v;

      annotation(smoothOrder=1,
        Documentation(info="<html>
<p>Returns the specific enthalpy of saturated sodium vapour as liquid enthalpy plus latent heat,
<code>h_v = h_l + dh_lv</code>, with h<sub>l</sub> from
<a href=\"modelica://ATHOS.Media.Sodium.LiquidEnthalpy_fun\">LiquidEnthalpy_fun</a> and the latent heat of [FL]
(see <a href=\"modelica://ATHOS.Media.Sodium.VaporDensity_fun\">VaporDensity_fun</a>).</p>
<p>The temperature is clamped to [T<sub>m</sub> = 371 K, 1500 K] before evaluation: outside this interval the function returns the value at the nearest end and its derivative is zero.</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[FL]</td>
    <td valign=\"top\">J.K. Fink, L. Leibowitz, <em>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</em>, ANL/RE-95/2, Argonne National Laboratory, 1995.</td></tr>
</table>
</html>"));
    end VaporEnthalpy_fun;

    function SaturationPressure_fun
      "Saturation pressure of sodium"
      extends Modelica.Icons.Function;

      input SI.Temperature T_in "Temperature";
      output SI.Pressure p "Saturation pressure";

    protected SI.Temperature T "Temperature clamped to [Tm, 1500 K]";

    algorithm

      T :=max(Tm, min(1500, T_in));

      p := exp(11.9463 - 12633.73/T - 0.4672*log(T)) * 10^6;

      annotation(smoothOrder=1,
        Documentation(info="<html>
<p>Returns the saturation pressure of sodium [FL]:</p>
<blockquote><pre>
ln(p/MPa) = 11.9463 - 12633.73/T - 0.4672 ln(T)
</pre></blockquote>
<p>The temperature is clamped to [T<sub>m</sub> = 371 K, 1500 K] before evaluation: outside this interval the function returns the value at the nearest end and its derivative is zero.</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[FL]</td>
    <td valign=\"top\">J.K. Fink, L. Leibowitz, <em>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</em>, ANL/RE-95/2, Argonne National Laboratory, 1995.</td></tr>
</table>
</html>"));
    end SaturationPressure_fun;

    function SaturationTemperature_fun
      "Saturation temperature of sodium at a given pressure"
      extends Modelica.Icons.Function;
      input SI.Pressure p_in "Pressure";
      output SI.Temperature T "Saturation temperature";
    protected
      SI.Pressure p "Pressure clamped to the saturation range of [Tm, 1500 K]";
      Real lnp "ln(p/MPa)";
      SI.Temperature Tk "Fixed-point iterate";
    algorithm

      // Clamp to the pressure range corresponding to T in [Tm, 1500] K
      p := max(SaturationPressure_fun(Tm), min(SaturationPressure_fun(1500), p_in));
      lnp := log(p*1e-6);
      Tk := 1000;
      for iter in 1:6 loop
        Tk := 12633.73/(11.9463 - lnp - 0.4672*log(Tk));
      end for;
      T := Tk;

      annotation(smoothOrder=1,
        Documentation(info="<html>
<p>Returns the saturation temperature at the pressure <code>p_in</code>, by explicit inversion of
<a href=\"modelica://ATHOS.Media.Sodium.SaturationPressure_fun\">SaturationPressure_fun</a> ([FL]) with the fixed-point
iteration</p>
<blockquote><pre>
T = 12633.73/(11.9463 - ln(p/MPa) - 0.4672 ln(T))
</pre></blockquote>
<p>The map is a strong contraction (|f'| &lt; 0.05 over the whole range), so six iterations from the fixed initial
guess of 1000 K converge to machine precision: no nonlinear equation is generated in the models. The pressure is first
clamped to the saturation range of [T<sub>m</sub>, 1500 K]. The function is a smooth composition of smooth functions
(<code>smoothOrder=1</code>). It is used by the 3-equation vapour core for the interfacial temperature
T<sub>int</sub> = T<sub>sat</sub>(p).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[FL]</td>
    <td valign=\"top\">J.K. Fink, L. Leibowitz, <em>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</em>, ANL/RE-95/2, Argonne National Laboratory, 1995.</td></tr>
</table>
</html>"));
    end SaturationTemperature_fun;

    function LiquidViscosity_fun
      "Dynamic viscosity of liquid sodium"
      extends Modelica.Icons.Function;
    input SI.Temperature T_in "Temperature";
    output SI.DynamicViscosity mu "Liquid dynamic viscosity";
    protected SI.Temperature T "Temperature clamped to [Tm, 1500 K]";
    algorithm

      T :=max(Tm, min(1500, T_in));
      mu := exp(-6.4406 - 0.3958*log(T) + 556.835/T);

      annotation(smoothOrder=1,
        Documentation(info="<html>
<p>Returns the dynamic viscosity of liquid sodium [FL]:</p>
<blockquote><pre>
ln(mu/(Pa s)) = -6.4406 - 0.3958 ln(T) + 556.835/T
</pre></blockquote>
<p>The temperature is clamped to [T<sub>m</sub> = 371 K, 1500 K] before evaluation: outside this interval the function returns the value at the nearest end and its derivative is zero.</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[FL]</td>
    <td valign=\"top\">J.K. Fink, L. Leibowitz, <em>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</em>, ANL/RE-95/2, Argonne National Laboratory, 1995.</td></tr>
</table>
</html>"));
    end LiquidViscosity_fun;

    function LiquidThermalConductivity_fun
      "Thermal conductivity of liquid sodium"
      extends Modelica.Icons.Function;
    input SI.Temperature T_in "Temperature";
    output SI.ThermalConductivity k_l "Liquid thermal conductivity";

    protected SI.Temperature T "Temperature clamped to [Tm, 1500 K]";
    algorithm

      T := max(Tm, min(T_in, 1500));

      k_l := 124.67 - 0.11381 * T + (5.5226e-5) * T^2 - (1.1842e-8) * T^3;

      annotation(smoothOrder=1,
        Documentation(info="<html>
<p>Returns the thermal conductivity of liquid sodium [FL]:</p>
<blockquote><pre>
k_l = 124.67 - 0.11381 T + 5.5226e-5 T^2 - 1.1842e-8 T^3   [W/(m K)]
</pre></blockquote>
<p>The temperature is clamped to [T<sub>m</sub> = 371 K, 1500 K] before evaluation: outside this interval the function returns the value at the nearest end and its derivative is zero.</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[FL]</td>
    <td valign=\"top\">J.K. Fink, L. Leibowitz, <em>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</em>, ANL/RE-95/2, Argonne National Laboratory, 1995.</td></tr>
</table>
</html>"));
    end LiquidThermalConductivity_fun;

    function VaporViscosity_fun
      "Dynamic viscosity of saturated sodium vapour"
      extends Modelica.Icons.Function;
    input SI.Temperature T_in "Temperature";
    output SI.DynamicViscosity viscosity_v "Vapour dynamic viscosity";
    protected SI.Temperature T "Temperature clamped to [Tm, 1500 K]";
    algorithm

      T := max(Tm, min(T_in, 1500));
      viscosity_v := 0.00041337887*(0.03427 + 8.176*10^(-6)*((T*(9/5)) - 459.67));

      annotation(smoothOrder=1,
        Documentation(info="<html>
<p>Returns the dynamic viscosity of saturated sodium vapour from a linear fit, in lb/(ft h) against degF, of the
saturated-curve values of [NaK], Table 1.5:</p>
<blockquote><pre>
mu_v = 4.1337887e-4 (0.03427 + 8.176e-6 t_F)   [Pa s],   t_F = 9/5 T - 459.67
</pre></blockquote>
<p>The fit reproduces the tabulated values within 0.2 % between 700 and 1400 K.</p>
<p>The temperature is clamped to [T<sub>m</sub> = 371 K, 1500 K] before evaluation: outside this interval the function returns the value at the nearest end and its derivative is zero.</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[NaK]</td>
    <td valign=\"top\">O.J. Foust (Ed.), <em>Sodium-NaK Engineering Handbook, Vol. I: Sodium Chemistry and Physical Properties</em>, Gordon and Breach, New York, 1972.</td></tr>
</table>
</html>"));
    end VaporViscosity_fun;

    function VaporSoundSpeed_fun
        "Frozen sound speed of sodium vapour (monatomic ideal gas)"
      extends Modelica.Icons.Function;
        input SI.Temperature T_in "Temperature";
        output SI.Velocity v "Frozen sound speed";
    protected
        SI.Temperature T "Temperature clamped to [Tm, 1500 K]";
    algorithm
        T := max(Tm, min(1500, T_in));
        v := sqrt((gamma * R * T) / Mg);

      annotation(smoothOrder=1,
        Documentation(info="<html>
<p>Returns the frozen sound speed of sodium vapour treated as a monatomic ideal gas,
<code>c = sqrt(gamma R T/Mg)</code> with <code>gamma</code> = 5/3. It is the wave speed of the compressible
3-equation vapour core. It is <b>not</b> the characteristic speed of the saturated 2-equation system: use
<a href=\"modelica://ATHOS.Media.Sodium.VaporSoundSpeedSat_fun\">VaporSoundSpeedSat_fun</a> there.</p>
<p>The temperature is clamped to [T<sub>m</sub> = 371 K, 1500 K] before evaluation: outside this interval the function returns the value at the nearest end and its derivative is zero.</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
</html>"));
    end VaporSoundSpeed_fun;

    function VaporSoundSpeedSat_fun
        "Characteristic speed of the saturated (barotropic) sodium vapour"
      extends Modelica.Icons.Function;
        input SI.Temperature T_in "Temperature";
        output SI.Velocity c "Characteristic speed";
    protected
        SI.Temperature T "Temperature clamped to [Tm + dT, 1500 K - dT]";
        SI.Pressure p "Saturation pressure";
        SI.DerPressureByTemperature dpdT "Slope of the saturation curve dp_sat/dT";
        SI.DerDensityByTemperature drhodT "Slope of the saturated vapour density drho_v,sat/dT";
        constant SI.Temperature dT = 0.1 "Finite-difference step";
    algorithm
        T := max(Tm + dT, min(1500 - dT, T_in));
        p := SaturationPressure_fun(T);
        dpdT := p*(12633.73/T^2 - 0.4672/T);
        drhodT := (VaporDensity_fun(T + dT) - VaporDensity_fun(T - dT))/(2*dT);
        c := sqrt(max(dpdT/max(drhodT, 1e-15), 1));

      annotation(smoothOrder=1,
        Documentation(info="<html>
<p>Returns the characteristic speed of the saturated vapour system, in which p = p<sub>sat</sub>(T) and
rho = rho<sub>v,sat</sub>(T) (barotropic):</p>
<blockquote><pre>
c_sat^2 = (dp_sat/dT)/(drho_v,sat/dT)
</pre></blockquote>
<p>dp<sub>sat</sub>/dT is analytic; drho<sub>v,sat</sub>/dT is a central finite difference of
<a href=\"modelica://ATHOS.Media.Sodium.VaporDensity_fun\">VaporDensity_fun</a> with a step of 0.1 K. The temperature is
clamped to [T<sub>m</sub> + 0.1 K, 1500 K - 0.1 K].</p>
<p>For sodium at 800 K c<sub>sat</sub> is about 20-25 % lower than the frozen ideal-gas value; using the frozen speed in
the numerical flux of the 2-equation core would add spurious dissipation. It is also the sound speed of the Mach
indicator of the 2-equation heat pipe (OperatingLimits.SoundSpeed.Saturated).</p>
</html>"));
    end VaporSoundSpeedSat_fun;

    function SurfaceTension_fun
      "Surface tension of liquid sodium"
      extends Modelica.Icons.Function;
    input SI.Temperature T_in "Temperature";
    output SI.SurfaceTension sigma "Surface tension";
    protected SI.Temperature T "Temperature clamped to [Tm, 1500 K]";
    algorithm

      T := max(Tm, min(T_in, 1500));

      sigma := (240.5*((1 - T/(2503.7))^(1.126)))*10^(-3);

      annotation(smoothOrder=1,
        Documentation(info="<html>
<p>Returns the surface tension of liquid sodium [FL]:</p>
<blockquote><pre>
sigma = 240.5 (1 - T/2503.7)^1.126   [mN/m]
</pre></blockquote>
<p>The temperature is clamped to [T<sub>m</sub> = 371 K, 1500 K] before evaluation: outside this interval the function returns the value at the nearest end and its derivative is zero.</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[FL]</td>
    <td valign=\"top\">J.K. Fink, L. Leibowitz, <em>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</em>, ANL/RE-95/2, Argonne National Laboratory, 1995.</td></tr>
</table>
</html>"));
    end SurfaceTension_fun;

    function LiquidHeatCapacity_fun
      "Specific heat capacity of liquid sodium (table)"
      extends Modelica.Icons.Function;

      input SI.Temperature T_in "Temperature";
      output SI.SpecificHeatCapacity cp_l "Liquid specific heat capacity";

    protected

      SI.Temperature T "Temperature clamped to [Tm, 1500 K]";

      constant Real table[:,2] = [
        371, 1380;
        400, 1372;
        450, 1352;
        500, 1334;
        550, 1317;
        600, 1301;
        650, 1288;
        700, 1277;
        750, 1267;
        800, 1260;
        850, 1255;
        900, 1252;
        950, 1251;
        1000,1252;
        1050,1256;
        1100,1261;
        1150,1269;
        1200,1279;
        1250,1291;
        1300,1305;
        1350,1321;
        1400,1340;
        1450,1361;
        1500,1384] "Table: temperature in K (column 1), specific heat capacity in J/(kg.K) (column 2)";

    algorithm

      T :=max(Tm, min(1500, T_in));

      cp_l := Modelica.Math.Vectors.interpolate(table[:,1], table[:,2], T);

      annotation (Documentation(info="<html>
<p>Returns the specific heat capacity at constant pressure of liquid sodium by piecewise-linear interpolation of
a table every 50 K between 371 and 1500 K. The values at the 100 K steps are those of [FL], Table 1.1-5 (at 371 K the
table has 1380 instead of 1383 J/(kg K)); the intermediate points are not in that table.</p>
<p>The temperature is clamped to [T<sub>m</sub> = 371 K, 1500 K] before evaluation: outside this interval the function returns the value at the nearest end and its derivative is zero.</p>
<p>The function is only continuous (C0) and has no <code>smoothOrder</code> annotation: in the heat-pipe models it only
enters the heat capacity rho c<sub>p</sub> algebraically and must not be used inside relations that are differentiated.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[FL]</td>
    <td valign=\"top\">J.K. Fink, L. Leibowitz, <em>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</em>, ANL/RE-95/2, Argonne National Laboratory, 1995.</td></tr>
</table>
</html>"));
    end LiquidHeatCapacity_fun;

    block VaporEnthalpyDensity_block
    "Density and specific enthalpy of sodium vapour at (p, T), quasi-chemical model"
    extends Modelica.Blocks.Icons.Block;

    import Modelica.Constants;
    import SI = Modelica.Units.SI;

    // --- Input ---
    input SI.Pressure p_in "Input pressure";
    input SI.Temperature T_in "Input temperature";

    // --- Output ---
    output SI.Density rho "Density";
    output SI.SpecificEnthalpy h "Specific enthalpy";

      protected

    constant SI.MolarHeatCapacity R = 8.314462618 "Universal gas constant";
    constant SI.MolarMass M_Na = 22.98977e-3 "Molar mass of the monomer";

    SI.Pressure p "Pressure";
    SI.Temperature T "Temperature clamped to [400, 1500 K]";
    Real P_atm "Pressure in atm";
    Real T_R "Temperature in Rankine";

    Real ln_k2, k2 "Dimer equilibrium constants";
    Real ln_k4, k4 "Tetramer equilibrium constants";

    Real N1(start=0.8, min=0.0001, max=1) "Monomer mole fraction";
    Real N2(min=0, max=1) "Dimer mole fraction";
    Real N4(min=0, max=1) "Tetramer mole fraction";

    SI.MolarMass M_mix "Mean molar mass of the mixture";

    // Liquid thermodynamic variables
    SI.SpecificEnthalpy h_liq "Saturated liquid specific enthalpy at T";
    // Partial enthalpies
    SI.MolarEnthalpy dH1, dH2, dH4 "Species enthalpies of formation from the liquid";

    // Final values
    SI.MolarEnthalpy num "Numerator of the mixture enthalpy, sum(N_i dH_i)";
    SI.MolarMass den "Denominator of the mixture enthalpy, mass per mole of mixture";
    SI.SpecificEnergy DeltaHg "Enthalpy of the vapour mixture above the saturated liquid";

    equation

    // Clamping
    p = p_in;
    T =  max(400, min(1500, T_in));
    // Conversion
    P_atm = p / 101325.0;
    T_R = T * 9/5;

    // Equilibrium constants by Stone et al Eq. 12
    ln_k2 = -9.95845 + (16588.3 / T_R);
    k2 = exp(ln_k2);
    ln_k4 = -24.5912 + (37589.7 / T_R);
    k4 = exp(ln_k4);

    // Mole fractions equations
    N1 + N2 + N4 = 1.0;
    N2 = k2 * P_atm * N1^2;
    N4 = k4 * (P_atm^3) * N1^4;

    // --- Density ---

    M_mix = (N1 * M_Na) + (N2 * 2 * M_Na) + (N4 * 4 * M_Na);

    rho = (p * M_mix) / (R * T);

    // --- Enthalpy ---

    // Compute liquid enthalpy
    h_liq = LiquidEnthalpy_fun(T);
    // Species enthalpies
    dH1 = 107844.0 - 14.4203 * T + 7.05130e-3 * (T^2) - 2.57107e-6 * (T^3) + 14184.0 / T;
    dH2 = 2.0 * dH1 - 76584.0;
    dH4 = 4.0 * dH1 - 173544.0;

    // --- Mix enthalpy Eq. 8 ---
    // Numerator
    num = N1 * dH1 + N2 * dH2 + N4 * dH4;
    // Denominator
    den = min(1e1, 22.98977e-3 * (N1 + 2.0 * N2 + 4.0 * N4));

    DeltaHg = num / den;

    h = h_liq + DeltaHg;

      annotation (Documentation(info="<html>
<p>Computes density and specific enthalpy of sodium vapour at the given pressure and temperature with the
quasi-chemical model: an ideal mixture of monomers, dimers and tetramers in chemical equilibrium.</p>
<blockquote><pre>
N1 + N2 + N4 = 1,   N2 = k2 P N1^2,   N4 = k4 P^3 N1^4         (P in atm)
ln k2 = -9.95845 + 16588.3/T_R,   ln k4 = -24.5912 + 37589.7/T_R   (T_R in degR)
rho = p M_mix/(R T),   M_mix = M (N1 + 2 N2 + 4 N4)
h = h_l(T) + (N1 dH1 + N2 dH2 + N4 dH4)/(N1 M + 2 N2 M + 4 N4 M)
</pre></blockquote>
<p>where dH<sub>i</sub> are the enthalpies of formation of the species from the liquid and h<sub>l</sub> is
<a href=\"modelica://ATHOS.Media.Sodium.LiquidEnthalpy_fun\">LiquidEnthalpy_fun</a>. The monomer fraction N1 is the
unknown of a small nonlinear equation. The temperature is clamped to [400, 1500] K: below 400 K the block no longer
depends on T, so the 3-equation core needs a vapour temperature above 400 K (startup: <code>T_floor</code>).</p>
<p>Used by the 3-equation vapour core (Components.Parts.VaporCore3Eqs) as equation of state of the vapour.</p>
</html>"));
    end VaporEnthalpyDensity_block;

      annotation (Documentation(info="<html>
<p>Properties of sodium for the heat-pipe components, valid between the melting point
(<code>Tm</code> = 371 K) and 1500 K; every function clamps its temperature to this interval.</p>
<h4>Sources</h4>
<ul>
<li>Saturation pressure, liquid density, liquid enthalpy, latent heat, liquid viscosity, liquid thermal conductivity,
liquid heat capacity and surface tension: correlations and tables of [FL].</li>
<li>Saturated-vapour density: Clapeyron equation with the latent heat and the slope of the saturation curve of [FL].</li>
<li>Vapour viscosity: linear fit of the saturated-curve values of [NaK], Table 1.5.</li>
<li>Vapour equation of state of the 3-equation core: quasi-chemical model (monomers, dimers, tetramers) of
<code>VaporEnthalpyDensity_block</code>.</li>
</ul>
<h4>Smoothness</h4>
<p>The analytic functions carry <code>smoothOrder=1</code>, since the vapour temperature is a state of the vapour cores
and rho<sub>v</sub>(T) is differentiated by the tool. <code>LiquidHeatCapacity_fun</code> is a piecewise-linear table
(continuous only): it enters the models only algebraically and must not be differentiated.</p>
<h4>Constants</h4>
<p><code>Mg</code> molar mass of the monomer; <code>R</code>, <code>Rg</code> universal and specific gas constants;
<code>Na</code> Avogadro number; <code>m</code> mass of one atom; <code>gamma</code> = 5/3 (frozen sound speed only);
<code>k_solid</code>, <code>rho_solid</code>, <code>c_solid</code>, <code>H_fus</code>, <code>Tm</code>: solid phase and
melting (conduction-based heat pipe).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[FL]</td>
    <td valign=\"top\">J.K. Fink, L. Leibowitz, <em>Thermodynamic and Transport Properties of Sodium Liquid and Vapor</em>, ANL/RE-95/2, Argonne National Laboratory, 1995.</td></tr>
<tr><td valign=\"top\">[NaK]</td>
    <td valign=\"top\">O.J. Foust (Ed.), <em>Sodium-NaK Engineering Handbook, Vol. I: Sodium Chemistry and Physical Properties</em>, Gordon and Breach, New York, 1972.</td></tr>
</table>
</html>"));
    end Sodium;

    package Potassium
      "Potassium: liquid and saturated-vapour properties ([E66], [NaK])"

      extends Modelica.Icons.VariantsPackage;

      // Potassium constant properties
      constant SI.MolarMass Mg = 39.10e-3
        "Molar mass of monatomic potassium vapour (used in the frozen sound speed and in the kinetic-theory
     interfacial coefficient)";
      constant SI.MolarHeatCapacity R = 8.314 "Universal gas constant (value of ATHOS 1.0, used by the frozen sound speed)";
      constant SI.SpecificHeatCapacity Rg = Modelica.Constants.R/Mg "Specific gas constant of monatomic potassium vapour";
      constant Real Na(unit="1/mol") = 6.022e23 "Avogadro number";
      constant SI.Mass m = Mg/Na "Mass of one potassium atom, Mg/Na";
      constant Real gamma = 1.667 "Ratio of specific heats of the monatomic ideal gas (5/3), frozen sound speed only";
      constant SI.ThermalConductivity k_solid = 102.5 "Thermal conductivity of solid potassium";
      constant SI.Density rho_solid = 860 "Density of solid potassium";
      constant SI.Temperature Tm = 337 "Melting temperature; lower clamp of every property function";
      constant SI.SpecificHeatCapacity c_solid = 757 "Specific heat capacity of solid potassium";
      constant SI.SpecificEnthalpy H_fus = 5.95e4 "Latent heat of fusion";
      constant SI.Temperature Tc = 2228.0 "Critical temperature (used by the latent-heat fit)";

      // Coefficients of the saturation curve ([E66]): log10(p/atm) = A_ps - B_ps/T_R - C_ps*log10(T_R), T_R in degR
      constant Real A_ps = 6.12758 "Constant term of the saturation curve of [E66]";
      constant Real B_ps = 8128.77 "Coefficient of 1/T_R of the saturation curve of [E66], in degR";
      constant Real C_ps = 0.53299 "Coefficient of log10(T_R) of the saturation curve of [E66]";

      // Coefficients of the latent-heat fit (quasi-chemical model, as ATHOS 1.0): dh_v = (1 - T/Tc)^beta*(p1 + p2 Tr + p3 Tr^2 + p4 Tr^3)
      constant Real beta = 0.606970 "Exponent of the latent-heat fit";
      constant SI.SpecificEnthalpy p1 = 2.258722e+06 "Coefficient of the latent-heat fit";
      constant SI.SpecificEnthalpy p2 = 1.468797e+06 "Coefficient of Tr of the latent-heat fit";
      constant SI.SpecificEnthalpy p3 = -1.577052e+06 "Coefficient of Tr^2 of the latent-heat fit";
      constant SI.SpecificEnthalpy p4 = 2.041181e+06 "Coefficient of Tr^3 of the latent-heat fit";

      function SaturationPressure_fun
        "Saturation pressure of potassium"
        extends Modelica.Icons.Function;
        input SI.Temperature T_in "Temperature";
        output SI.Pressure p "Saturation pressure";
      protected
        Real T_R "Temperature clamped to [Tm, 1600 K], in degR";
        Real log10_p_atm "log10 of the saturation pressure in atm";
        Real p_atm "Saturation pressure in atm";
      algorithm
        T_R := noEvent(max(Tm, min(T_in, 1600)))*1.8;
        log10_p_atm := A_ps - (B_ps/T_R) - C_ps*log10(T_R);
        p_atm := 10^(log10_p_atm);
        p := p_atm*101325.0;
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns the saturation pressure of potassium [E66]:</p>
<blockquote><pre>
log10(p/atm) = 6.12758 - 8128.77/T_R - 0.53299 log10(T_R),   T_R = 1.8 T  [degR]
</pre></blockquote>
<p>The temperature is clamped to [T<sub>m</sub> = 337 K, 1600 K] before evaluation.</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[E66]</td>
    <td valign=\"top\">C.T. Ewing, J.P. Stone, J.R. Spann, R.R. Miller, <em>High-Temperature Properties of Potassium</em>, Journal of Chemical and Engineering Data 11(4) (1966) 460-468. <a href=\"https://doi.org/10.1021/je60031a004\">doi:10.1021/je60031a004</a></td></tr>
</table>
</html>"));
      end SaturationPressure_fun;

      function SaturationTemperature_fun
        "Saturation temperature of potassium at a given pressure"
        extends Modelica.Icons.Function;
        input SI.Pressure p_in "Pressure";
        output SI.Temperature T "Saturation temperature";
      protected
        SI.Pressure p "Pressure clamped to the saturation range of [Tm, 1600 K]";
        Real log10_p_atm "log10 of the pressure in atm";
        Real T_R "Fixed-point iterate, temperature in degR";
      algorithm
        p := max(SaturationPressure_fun(Tm), min(SaturationPressure_fun(1600), p_in));
        log10_p_atm := log10(p/101325.0);
        T_R := 1800;
        for iter in 1:10 loop
          T_R := B_ps/(A_ps - log10_p_atm - C_ps*log10(T_R));
        end for;
        T := T_R/1.8;
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns the saturation temperature at the pressure <code>p_in</code>, by explicit inversion of the saturation curve of [E66]
(<a href=\"modelica://ATHOS.Media.Potassium.SaturationPressure_fun\">SaturationPressure_fun</a>) with the fixed-point
iteration</p>
<blockquote><pre>
T_R = B_ps/(A_ps - log10(p/atm) - C_ps log10(T_R))
</pre></blockquote>
<p>The map is a contraction (|f'| = C<sub>ps</sub> T<sub>R</sub>/(ln(10) B<sub>ps</sub>) &lt; 0.09 up to 1600 K): ten
iterations from 1000 K leave an error below 1e-7 K. The pressure is first clamped to the saturation range of
[T<sub>m</sub>, 1600 K]. Used by the 3-equation vapour core for the interfacial temperature.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[E66]</td>
    <td valign=\"top\">C.T. Ewing, J.P. Stone, J.R. Spann, R.R. Miller, <em>High-Temperature Properties of Potassium</em>, Journal of Chemical and Engineering Data 11(4) (1966) 460-468. <a href=\"https://doi.org/10.1021/je60031a004\">doi:10.1021/je60031a004</a></td></tr>
</table>
</html>"));
      end SaturationTemperature_fun;

      function LiquidDensity_fun
        "Density of saturated liquid potassium"
        extends Modelica.Icons.Function;
        input SI.Temperature T_in "Temperature";
        output SI.Density rho_l "Liquid density";
      protected
        Real T_F "Temperature clamped to [Tm, 1600 K], in degF";
        Real rho_lb_ft3 "Liquid density in lb/ft3";
      algorithm
        T_F := (noEvent(max(Tm, min(T_in, 1600))) - 273.15)*1.8 + 32.0;
        rho_lb_ft3 := 52.768 - (7.4975e-3)*T_F - (0.5255e-6)*(T_F^2) + (0.0498e-9)*(T_F^3);
        rho_l := rho_lb_ft3*16.018463;
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns the density of saturated liquid potassium [E66]:</p>
<blockquote><pre>
rho_l = 52.768 - 7.4975e-3 t_F - 0.5255e-6 t_F^2 + 0.0498e-9 t_F^3   [lb/ft3],   t_F in degF
</pre></blockquote>
<p>The temperature is clamped to [T<sub>m</sub> = 337 K, 1600 K] before evaluation.</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[E66]</td>
    <td valign=\"top\">C.T. Ewing, J.P. Stone, J.R. Spann, R.R. Miller, <em>High-Temperature Properties of Potassium</em>, Journal of Chemical and Engineering Data 11(4) (1966) 460-468. <a href=\"https://doi.org/10.1021/je60031a004\">doi:10.1021/je60031a004</a></td></tr>
</table>
</html>"));
      end LiquidDensity_fun;

      function LiquidEnthalpy_fun
        "Specific enthalpy of saturated liquid potassium"
        extends Modelica.Icons.Function;
        input SI.Temperature T_in "Temperature";
        output SI.SpecificEnthalpy h_l "Liquid specific enthalpy";
      protected
        Real T_F "Temperature clamped to [Tm, 1600 K], in degF";
        Real h_btu_lb "Liquid specific enthalpy in Btu/lb";
      algorithm
        T_F := (noEvent(max(Tm, min(T_in, 1600))) - 273.15)*1.8 + 32.0;
        h_btu_lb := 87.8783 + 0.2022*T_F - (0.2177e-4)*(T_F^2) + (0.07741e-7)*(T_F^3);
        h_l := h_btu_lb*2324.4;
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns the specific enthalpy of saturated liquid potassium [E66]:</p>
<blockquote><pre>
h_l = 87.8783 + 0.2022 t_F - 0.2177e-4 t_F^2 + 0.07741e-7 t_F^3   [Btu/lb],   t_F in degF
</pre></blockquote>
<p>The temperature is clamped to [T<sub>m</sub> = 337 K, 1600 K] before evaluation.</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[E66]</td>
    <td valign=\"top\">C.T. Ewing, J.P. Stone, J.R. Spann, R.R. Miller, <em>High-Temperature Properties of Potassium</em>, Journal of Chemical and Engineering Data 11(4) (1966) 460-468. <a href=\"https://doi.org/10.1021/je60031a004\">doi:10.1021/je60031a004</a></td></tr>
</table>
</html>"));
      end LiquidEnthalpy_fun;

      function VaporDensity_fun
        "Density of saturated potassium vapour (Clapeyron equation)"
        extends Modelica.Icons.Function;
        input SI.Temperature T_in "Temperature";
        output SI.Density rho_v "Saturated vapour density";
      protected
        SI.Temperature T "Temperature clamped to [Tm, 1500 K]";
        Real Tr "Reduced temperature T/Tc";
        SI.Density rho_l "Saturated liquid density";
        SI.SpecificEnthalpy delta_h_v "Latent heat of vaporization";
        SI.DerPressureByTemperature gamma_sigma "Slope dp_sat/dT of the saturation curve of SaturationPressure_fun";
      algorithm
        T := max(Tm, min(T_in, 1500));
        Tr := T/Tc;
        rho_l := LiquidDensity_fun(T);
        delta_h_v := (1 - Tr)^beta*(p1 + p2*Tr + p3*Tr^2 + p4*Tr^3);
        gamma_sigma := SaturationPressure_fun(T)*(Modelica.Math.log(10)*B_ps/(1.8*T^2) - C_ps/T);
        rho_v := 1/(delta_h_v/(T*gamma_sigma) + 1/rho_l);
        annotation (smoothOrder=1, Documentation(info="<html>
<p>Returns the density of saturated potassium vapour from the Clapeyron equation,
<code>1/rho_v = dh_lv/(T dp_sat/dT) + 1/rho_l</code>, with the latent heat of the quasi-chemical model fitted as</p>
<blockquote><pre>
dh_lv = (1 - T_r)^beta (p1 + p2 T_r + p3 T_r^2 + p4 T_r^3),   T_r = T/Tc,  Tc = 2228 K
</pre></blockquote>
<p>(latent-heat fit as ATHOS 1.0 [ATHOS]) and dp<sub>sat</sub>/dT, the analytic derivative of the saturation curve of
<a href=\"modelica://ATHOS.Media.Potassium.SaturationPressure_fun\">SaturationPressure_fun</a> [E66],</p>
<blockquote><pre>
dp_sat/dT = p_sat (ln(10) B_ps/(1.8 T^2) - C_ps/T)
</pre></blockquote>
<p>so that rho<sub>v</sub> is consistent with p<sub>sat</sub>(T) of this package. Between 700 and 1500 K it agrees
within 1 % with the density of the quasi-chemical equation of state
(<a href=\"modelica://ATHOS.Media.Potassium.VaporEnthalpyDensity_block\">VaporEnthalpyDensity_block</a>) at
p<sub>sat</sub>(T).</p>
<p>The temperature is clamped to [T<sub>m</sub>, 1500 K].</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[ATHOS]</td>
    <td valign=\"top\">L. Tutolo, R. Boccelli, S. Lorenzi, <em>A Multi-Fidelity Object-Oriented Modelica Library for Liquid-Metal Heat Pipes in Space Nuclear Systems</em>, Nuclear Engineering and Design, submitted (under review).</td></tr>
<tr><td valign=\"top\">[E66]</td>
    <td valign=\"top\">C.T. Ewing, J.P. Stone, J.R. Spann, R.R. Miller, <em>High-Temperature Properties of Potassium</em>, Journal of Chemical and Engineering Data 11(4) (1966) 460-468. <a href=\"https://doi.org/10.1021/je60031a004\">doi:10.1021/je60031a004</a></td></tr>
</table>
</html>"));
      end VaporDensity_fun;

      function VaporEnthalpy_fun
        "Specific enthalpy of saturated potassium vapour"
        extends Modelica.Icons.Function;
        input SI.Temperature T_in "Temperature";
        output SI.SpecificEnthalpy h_v "Saturated vapour specific enthalpy";
      protected
        SI.Temperature T "Temperature clamped to [Tm, 1500 K]";
        Real Tr "Reduced temperature T/Tc";
        SI.SpecificEnthalpy h_l "Saturated liquid specific enthalpy";
        SI.SpecificEnthalpy delta_h_v "Latent heat of vaporization";
      algorithm
        T := max(Tm, min(T_in, 1500));
        Tr := T/Tc;
        h_l := LiquidEnthalpy_fun(T);
        delta_h_v := (1 - Tr)^beta*(p1 + p2*Tr + p3*Tr^2 + p4*Tr^3);
        h_v := h_l + delta_h_v;
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns the specific enthalpy of saturated potassium vapour as liquid enthalpy
(<a href=\"modelica://ATHOS.Media.Potassium.LiquidEnthalpy_fun\">LiquidEnthalpy_fun</a>) plus the latent-heat fit of the
quasi-chemical model (see <a href=\"modelica://ATHOS.Media.Potassium.VaporDensity_fun\">VaporDensity_fun</a>), as in
ATHOS 1.0 [ATHOS]. The temperature is clamped to [T<sub>m</sub>, 1500 K].</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[ATHOS]</td>
    <td valign=\"top\">L. Tutolo, R. Boccelli, S. Lorenzi, <em>A Multi-Fidelity Object-Oriented Modelica Library for Liquid-Metal Heat Pipes in Space Nuclear Systems</em>, Nuclear Engineering and Design, submitted (under review).</td></tr>
</table>
</html>"));
      end VaporEnthalpy_fun;

      function LiquidViscosity_fun
        "Dynamic viscosity of liquid potassium"
        extends Modelica.Icons.Function;
        input SI.Temperature T_in "Temperature";
        output SI.DynamicViscosity mu "Liquid dynamic viscosity";
      protected
        SI.Temperature T "Temperature clamped to [Tm, 1473.15 K]";
        SI.Density rho_kg_m3 "Liquid density";
        Real rho_cgs "Liquid density in g/cm3";
        Real eta_cP "Liquid dynamic viscosity in cP";
      algorithm
        T := noEvent(max(Tm, min(T_in, 1473.15)));
        rho_kg_m3 := LiquidDensity_fun(T);
        rho_cgs := rho_kg_m3/1000;
        // Break point at 380 degC (653.15 K)
        if T <= 653.15 then
          eta_cP := 0.1131*(rho_cgs^(1/3))*exp((680*rho_cgs)/T);
        else
          eta_cP := 0.0799*(rho_cgs^(1/3))*exp((978*rho_cgs)/T);
        end if;
        mu := eta_cP*0.001;
        annotation (Documentation(info="<html>
<p>Returns the dynamic viscosity of liquid potassium with the Andrade form of [NaK], Eqs. 1.14-1.15, two
branches joined at 380 degC (653.15 K):</p>
<blockquote><pre>
eta = 0.1131 rho^(1/3) exp(680 rho/T)   [cP]   for T &lt;= 653.15 K
eta = 0.0799 rho^(1/3) exp(978 rho/T)   [cP]   for T &gt;  653.15 K
</pre></blockquote>
<p>with rho the liquid density in g/cm<sup>3</sup>
(<a href=\"modelica://ATHOS.Media.Potassium.LiquidDensity_fun\">LiquidDensity_fun</a>). The temperature is clamped to
[T<sub>m</sub>, 1473.15 K]. The function is only continuous (break between the branches) and must not be
differentiated.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[NaK]</td>
    <td valign=\"top\">O.J. Foust (Ed.), <em>Sodium-NaK Engineering Handbook, Vol. I: Sodium Chemistry and Physical Properties</em>, Gordon and Breach, New York, 1972.</td></tr>
</table>
</html>"));
      end LiquidViscosity_fun;

      function LiquidThermalConductivity_fun
        "Thermal conductivity of liquid potassium"
        extends Modelica.Icons.Function;
        input SI.Temperature T_in "Temperature";
        output SI.ThermalConductivity k_l "Liquid thermal conductivity";
      protected
        SI.Temperature T "Temperature clamped to [Tm, 1423.15 K]";
        Real t_C "Temperature in degC";
        Real k_W_cmC "Liquid thermal conductivity in W/(cm.K)";
      algorithm
        T := noEvent(max(Tm, min(T_in, 1423.15)));
        t_C := T - 273.15;
        k_W_cmC := 0.438 - (2.22e-4)*t_C + 39.5/(t_C + 273.16);
        k_l := k_W_cmC*100.0;
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns the thermal conductivity of liquid potassium, [NaK] Eq. 1.51 (100-1150 degC, standard deviation about 3 % below 800 degC):</p>
<blockquote><pre>
k_l = 0.438 - 2.22e-4 t + 39.5/(t + 273.16)   [W/(cm K)],   t in degC
</pre></blockquote>
<p>The temperature is clamped to [T<sub>m</sub>, 1423.15 K].</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[NaK]</td>
    <td valign=\"top\">O.J. Foust (Ed.), <em>Sodium-NaK Engineering Handbook, Vol. I: Sodium Chemistry and Physical Properties</em>, Gordon and Breach, New York, 1972.</td></tr>
</table>
</html>"));
      end LiquidThermalConductivity_fun;

      function LiquidHeatCapacity_fun
        "Specific heat capacity of liquid potassium"
        extends Modelica.Icons.Function;
        input SI.Temperature T_in "Temperature";
        output SI.SpecificHeatCapacity cp_l "Liquid specific heat capacity";
      protected
        Real t "Temperature clamped to [Tm, 1423.15 K], in degC";
        Real cp_cal "Liquid specific heat capacity in cal/(g.K)";
      algorithm
        t := noEvent(max(Tm, min(T_in, 1423.15))) - 273.15;
        cp_cal := 0.2004 - 0.8777e-4*t + 1.097e-6*(t^2);
        cp_l := cp_cal*4184.0;
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns the specific heat capacity of liquid potassium [NaK]:</p>
<blockquote><pre>
c_p = 0.2004 - 0.8777e-4 t + 1.097e-6 t^2   [cal/(g K)],   t in degC
</pre></blockquote>
<p>The temperature is clamped to [T<sub>m</sub>, 1423.15 K].</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[NaK]</td>
    <td valign=\"top\">O.J. Foust (Ed.), <em>Sodium-NaK Engineering Handbook, Vol. I: Sodium Chemistry and Physical Properties</em>, Gordon and Breach, New York, 1972.</td></tr>
</table>
</html>"));
      end LiquidHeatCapacity_fun;

      function VaporViscosity_fun
        "Dynamic viscosity of saturated potassium vapour (table)"
        extends Modelica.Icons.Function;
        input SI.Temperature T_in "Temperature";
        output SI.DynamicViscosity viscosity_v "Vapour dynamic viscosity";
      protected
        SI.Temperature T "Temperature clamped to [700, 1500 K]";
        Real mu_mP "Vapour dynamic viscosity in mP (millipoise)";
        constant SI.Temperature T_table[9] = {700, 800, 900, 1000, 1100, 1200, 1300, 1400, 1500} "Temperatures of the table";
        constant Real mu_table[9] = {0.1256, 0.1410, 0.1546, 0.1667, 0.1780, 0.1885, 0.1991, 0.2033, 0.2202}
          "Vapour viscosity of the table, in mP (millipoise)";
      algorithm
        T := noEvent(max(700.0, min(T_in, 1500.0)));
        mu_mP := Modelica.Math.Vectors.interpolate(T_table, mu_table, T);
        viscosity_v := mu_mP*1e-4;
        annotation (Documentation(info="<html>
<p>Returns the dynamic viscosity of saturated potassium vapour by linear interpolation of the saturated-curve
values of [NaK], Table 1.6, every 100 K from 700 to 1500 K. The temperature is
clamped to [700, 1500] K. The function is only continuous (table) and must not be differentiated.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[NaK]</td>
    <td valign=\"top\">O.J. Foust (Ed.), <em>Sodium-NaK Engineering Handbook, Vol. I: Sodium Chemistry and Physical Properties</em>, Gordon and Breach, New York, 1972.</td></tr>
</table>
</html>"));
      end VaporViscosity_fun;

      function VaporSoundSpeed_fun
        "Frozen sound speed of potassium vapour (monatomic ideal gas)"
        extends Modelica.Icons.Function;
        input SI.Temperature T_in "Temperature";
        output SI.Velocity v "Frozen sound speed";
      protected
        SI.Temperature T "Temperature clamped to [Tm, 1500 K]";
      algorithm
        T := max(Tm, min(1500, T_in));
        v := sqrt((gamma*R*T)/Mg);
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns the frozen sound speed of potassium vapour treated as a monatomic ideal gas,
<code>c = sqrt(gamma R T/Mg)</code>, <code>gamma</code> = 5/3 (with R = 8.314 J/(mol K), as in ATHOS 1.0). Wave speed of
the 3-equation vapour core; not the characteristic speed of the saturated 2-equation system
(<a href=\"modelica://ATHOS.Media.Potassium.VaporSoundSpeedSat_fun\">VaporSoundSpeedSat_fun</a>). The temperature is
clamped to [T<sub>m</sub>, 1500 K].</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
</html>"));
      end VaporSoundSpeed_fun;

      function VaporSoundSpeedSat_fun
        "Characteristic speed of the saturated (barotropic) potassium vapour"
        extends Modelica.Icons.Function;
        input SI.Temperature T_in "Temperature";
        output SI.Velocity c "Characteristic speed";
      protected
        SI.Temperature T "Temperature clamped to [Tm + dT, 1500 K - dT]";
        Real T_R "Temperature in degR";
        SI.Pressure p "Saturation pressure";
        SI.DerPressureByTemperature dpdT "Slope of the saturation curve dp_sat/dT";
        SI.DerDensityByTemperature drhodT "Slope of the saturated vapour density drho_v,sat/dT";
        constant SI.Temperature dT = 0.1 "Finite-difference step";
      algorithm
        T := max(Tm + dT, min(1500 - dT, T_in));
        T_R := 1.8*T;
        p := SaturationPressure_fun(T);
        dpdT := p*1.8*(Modelica.Math.log(10)*B_ps/T_R^2 - C_ps/T_R);
        drhodT := (VaporDensity_fun(T + dT) - VaporDensity_fun(T - dT))/(2*dT);
        c := sqrt(max(dpdT/max(drhodT, 1e-15), 1));
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns <code>c_sat^2 = (dp_sat/dT)/(drho_v,sat/dT)</code> along the saturation curve, with dp<sub>sat</sub>/dT
analytic from the saturation curve of [E66] and drho<sub>v,sat</sub>/dT by central finite difference (step 0.1 K) of
<a href=\"modelica://ATHOS.Media.Potassium.VaporDensity_fun\">VaporDensity_fun</a>, the same method as
<a href=\"modelica://ATHOS.Media.Sodium.VaporSoundSpeedSat_fun\">Sodium.VaporSoundSpeedSat_fun</a>. The temperature is
clamped to [T<sub>m</sub> + 0.1 K, 1500 K - 0.1 K].</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[E66]</td>
    <td valign=\"top\">C.T. Ewing, J.P. Stone, J.R. Spann, R.R. Miller, <em>High-Temperature Properties of Potassium</em>, Journal of Chemical and Engineering Data 11(4) (1966) 460-468. <a href=\"https://doi.org/10.1021/je60031a004\">doi:10.1021/je60031a004</a></td></tr>
</table>
</html>"));
      end VaporSoundSpeedSat_fun;

      function SurfaceTension_fun
        "Surface tension of liquid potassium"
        extends Modelica.Icons.Function;
        input SI.Temperature T_in "Temperature";
        output SI.SurfaceTension sigma "Surface tension";
      protected
        SI.Temperature T "Temperature clamped to [Tm, 1500 K]";
      algorithm
        T := max(Tm, min(T_in, 1500));
        sigma := (115.7 - 0.064*(T - 273.15))*1e-3;
        annotation (smoothOrder=1, Documentation(info="<html>
<p>Returns the surface tension of liquid potassium, [NaK] Sec. 1-4.4(c), Eq. 1.35:</p>
<blockquote><pre>
sigma = 115.7 - 0.064 t   [dyn/cm],   t in degC
</pre></blockquote>
<p>Recommended relation obtained, as for sodium, by pooling the melting-point values and the temperature coefficients
of the available measurements. It is linear in t; above the measured ranges it is an extrapolation.</p>
<p>The temperature is clamped to [T<sub>m</sub>, 1500 K].</p>
<p>The function is smooth inside the clamp interval and carries <code>smoothOrder=1</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[NaK]</td>
    <td valign=\"top\">O.J. Foust (Ed.), <em>Sodium-NaK Engineering Handbook, Vol. I: Sodium Chemistry and Physical Properties</em>, Gordon and Breach, New York, 1972.</td></tr>
</table>
</html>"));
      end SurfaceTension_fun;

      block VaporEnthalpyDensity_block
        "Density and specific enthalpy of potassium vapour at (p, T), quasi-chemical model"
        extends Modelica.Blocks.Icons.Block;

        // --- Input ---
        input SI.Temperature T_in "Input temperature";
        input SI.Pressure p_in "Input pressure";

        // --- Output ---
        output SI.Density rho "Vapour density";
        output SI.SpecificEnthalpy h "Vapour specific enthalpy";

      protected
        SI.Temperature T_K "Temperature clamped to [Tm, 1500 K]";
        Real T_R "Temperature in degR";
        Real t_F "Temperature in degF";
        Real p_atm "Pressure in atm";
        constant Real R = 0.73024 "Universal gas constant in ft3.atm/(lb-mol.degR)";

        Real V_ideal "Molar volume of the ideal monomer gas in ft3/lb-mol";
        Real K2 "Dimerization constant in 1/atm";
        Real K4 "Tetramerization constant in 1/atm3";
        Real A_bar "Mean molecular weight of the mixture in lb/lb-mol";
        Real dHf1 "Enthalpy of vaporization to the monomer in Btu/lb-mol";
        Real dHf2 "Enthalpy of vaporization to the dimer in Btu/lb-mol";
        Real dHf4 "Enthalpy of vaporization to the tetramer in Btu/lb-mol";
        Real dHv "Enthalpy of the vapour mixture above the saturated liquid in Btu/lb";
        Real h_ls "Saturated liquid specific enthalpy in Btu/lb";
        Real h_gs_Btu "Vapour specific enthalpy in Btu/lb";

        // Mole fractions: three unknowns (see the documentation)
        Real X1(start=0.8, min=0.0001, max=1) "Monomer mole fraction";
        Real X2(min=0, max=1) "Dimer mole fraction";
        Real X4(min=0, max=1) "Tetramer mole fraction";

      equation
        // --- Clamping and conversions ---
        T_K = noEvent(max(Tm, min(1500.0, T_in)));
        T_R = T_K*1.8;
        t_F = T_R - 459.67;
        p_atm = p_in/101325.0;

        // --- Equilibrium constants ---
        K2 = exp(-8.9033 + 12250.1/T_R);
        K4 = exp(-23.394 + 31694.6/T_R);

        // --- Mole fractions: chemical equilibrium and closure ---
        X1 + X2 + X4 = 1.0;
        X2 = K2*p_atm*X1^2;
        X4 = K4*(p_atm^3)*X1^4;
        A_bar = 39.102*(X1 + 2.0*X2 + 4.0*X4);

        // --- Density: mixture molecular weight over the ideal monomer molar volume, lb/ft3 -> kg/m3 ---
        V_ideal = R*T_R/p_atm;
        rho = (A_bar/V_ideal)*16.01846;

        // --- Enthalpy ---
        h_ls = 87.8783 + 0.2022*t_F - 0.2177e-4*(t_F^2) + 0.07741e-7*(t_F^3);
        dHf1 = 21856.5 - 2.1734*T_R + 7.0470e-4*(T_R^2) - 1.6816e-7*(T_R^3);
        dHf2 = 2.0*dHf1 - 13500.0;
        dHf4 = 4.0*dHf1 - 34920.0;
        dHv = 1.8*(X1*dHf1 + X2*dHf2 + X4*dHf4)/A_bar;
        h_gs_Btu = h_ls + dHv;
        h = h_gs_Btu*2324.4;
        annotation (Documentation(info="<html>
<p>Computes density and specific enthalpy of potassium vapour at the given pressure and temperature with the
quasi-chemical model (monomers, dimers and tetramers in chemical equilibrium; POPROP formulation of [E66]):</p>
<blockquote><pre>
X1 + X2 + X4 = 1,   X2 = K2 P X1^2,   X4 = K4 P^3 X1^4
K2 = exp(-8.9033 + 12250.1/T_R),   K4 = exp(-23.394 + 31694.6/T_R)    (P in atm, T_R in degR)
rho = A_bar/V_ideal,   A_bar = 39.102 (X1 + 2 X2 + 4 X4),   V_ideal = R T_R/P
h = h_l(T) + 1.8 (X1 dHf1 + X2 dHf2 + X4 dHf4)/A_bar
</pre></blockquote>
<p>The three mole fractions are unknowns of a small nonlinear system (X1 &ge; 1e-4, X2 and X4 in [0, 1]), written as
in the sodium block (<a href=\"modelica://ATHOS.Media.Sodium.VaporEnthalpyDensity_block\">Media.Sodium.VaporEnthalpyDensity_block</a>).
Eliminating X2 and X4 gives the single equation 1 = K4 P^3 X1^4 + K2 P X1^2 + X1 with the same values; the form with
three unknowns makes the steady initialization of the 3-equation heat pipe more robust. The temperature is clamped to [T<sub>m</sub>, 1500 K].
Used by the 3-equation vapour core as equation of state of the vapour.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[E66]</td>
    <td valign=\"top\">C.T. Ewing, J.P. Stone, J.R. Spann, R.R. Miller, <em>High-Temperature Properties of Potassium</em>, Journal of Chemical and Engineering Data 11(4) (1966) 460-468. <a href=\"https://doi.org/10.1021/je60031a004\">doi:10.1021/je60031a004</a></td></tr>
</table>
</html>"));
      end VaporEnthalpyDensity_block;

      annotation (Documentation(info="<html>
<p>Properties of potassium with the same interface as <a href=\"modelica://ATHOS.Media.Sodium\">Sodium</a>
(every function used by the components). The upper clamp of the functions is 1500 K or 1600 K, as stated in each
function, and the lower one is the melting point <code>Tm</code> = 337 K.</p>
<h4>Sources</h4>
<ul>
<li>Saturation pressure, liquid density, liquid enthalpy: [E66].</li>
<li>Liquid viscosity (Eqs. 1.14-1.15), liquid thermal conductivity (Eq. 1.51), liquid heat capacity, surface tension
(Eq. 1.35) and vapour viscosity (Table 1.6): [NaK].</li>
<li>Latent heat and quasi-chemical block: as in [ATHOS]; the block follows the POPROP formulation of [E66].</li>
<li>Saturated-vapour density: Clapeyron equation with the latent heat above and the slope of the saturation curve of
[E66].</li>
<li><code>SaturationTemperature_fun</code> and <code>VaporSoundSpeedSat_fun</code> are derived from these correlations
(inversion and derivative of the saturation curve of [E66]), with no new data.</li>
</ul>
<h4>Smoothness</h4>
<p>The analytic functions carry <code>smoothOrder=1</code>. <code>LiquidViscosity_fun</code> (two branches joined at
380 degC) and <code>VaporViscosity_fun</code> (table) are only continuous and must not be differentiated.</p>
<h4>Constants</h4>
<p>As in Sodium, plus the coefficients of the saturation curve of [E66] (<code>A_ps</code>, <code>B_ps</code>,
<code>C_ps</code>), and of the latent-heat fit (<code>beta</code>, <code>p1</code>...<code>p4</code>, <code>Tc</code>).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[E66]</td>
    <td valign=\"top\">C.T. Ewing, J.P. Stone, J.R. Spann, R.R. Miller, <em>High-Temperature Properties of Potassium</em>, Journal of Chemical and Engineering Data 11(4) (1966) 460-468. <a href=\"https://doi.org/10.1021/je60031a004\">doi:10.1021/je60031a004</a></td></tr>
<tr><td valign=\"top\">[NaK]</td>
    <td valign=\"top\">O.J. Foust (Ed.), <em>Sodium-NaK Engineering Handbook, Vol. I: Sodium Chemistry and Physical Properties</em>, Gordon and Breach, New York, 1972.</td></tr>
<tr><td valign=\"top\">[ATHOS]</td>
    <td valign=\"top\">L. Tutolo, R. Boccelli, S. Lorenzi, <em>A Multi-Fidelity Object-Oriented Modelica Library for Liquid-Metal Heat Pipes in Space Nuclear Systems</em>, Nuclear Engineering and Design, submitted (under review).</td></tr>
</table>
</html>"));
    end Potassium;

    package Solids "Temperature-dependent properties of solid wall materials"
      extends Modelica.Icons.MaterialPropertiesPackage;

      partial package PartialSolidMaterial "Interface of a solid material: k(T), cp(T), rho(T)"
        extends Modelica.Icons.MaterialPropertiesPackage;
        constant String materialName = "unnamed";

        replaceable partial function thermalConductivity
          "Thermal conductivity of the material"
          extends Modelica.Icons.Function;
          input Modelica.Units.SI.Temperature T "Temperature";
          output Modelica.Units.SI.ThermalConductivity k "Thermal conductivity";
          annotation (Documentation(info="<html>
<p>Interface: thermal conductivity at the temperature <code>T</code>.</p>
</html>"));
        end thermalConductivity;

        replaceable partial function specificHeatCapacity
          "Specific heat capacity of the material"
          extends Modelica.Icons.Function;
          input Modelica.Units.SI.Temperature T "Temperature";
          output Modelica.Units.SI.SpecificHeatCapacity cp "Specific heat capacity";
          annotation (Documentation(info="<html>
<p>Interface: specific heat capacity at the temperature <code>T</code>.</p>
</html>"));
        end specificHeatCapacity;

        replaceable partial function density
          "Density of the material"
          extends Modelica.Icons.Function;
          input Modelica.Units.SI.Temperature T "Temperature";
          output Modelica.Units.SI.Density rho "Density";
          annotation (Documentation(info="<html>
<p>Interface: density at the temperature <code>T</code>.</p>
</html>"));
        end density;
        annotation (Documentation(info="<html>
<p>Interface of a solid material for the walls of the heat pipes: a name (<code>materialName</code>) and three
replaceable functions of temperature, <code>thermalConductivity</code>, <code>specificHeatCapacity</code> and
<code>density</code>. A new material extends this package and redeclares the three functions
(see <a href=\"modelica://ATHOS.Media.Solids.TZM\">TZM</a>).</p>
</html>"));
      end PartialSolidMaterial;

      package TZM "TZM molybdenum alloy (Mo-0.5Ti-0.08Zr-0.02C)"
        extends Modelica.Icons.MaterialPropertiesPackage;
        extends PartialSolidMaterial(materialName="TZM");

        constant Modelica.Units.SI.Temperature T_min = 300 "Lower end of the tabulated data";
        constant Modelica.Units.SI.Temperature T_max = 2600 "Upper end of the tabulated data";
        constant Boolean holdOutsideRange = true
          "true: clamp k and cp at the ends of the tabulated interval (no data beyond); false: extrapolate the fits";
        constant Modelica.Units.SI.Density rho_RT = 10220
          "Density at room temperature (Plansee/CERN value 10.22 g/cm3)";

        redeclare function extends thermalConductivity
          "Thermal conductivity of TZM (cubic fit, 300-2600 K)"
        protected
          Modelica.Units.SI.Temperature Tk "Temperature, clamped to [T_min, T_max] if holdOutsideRange";
        algorithm
          Tk := if holdOutsideRange then min(max(T, T_min), T_max) else T;
          k := 132.181 + Tk*(-0.01175 + Tk*(-1.4015e-05 + Tk*3.44611e-09));
          annotation (smoothOrder=1, Documentation(info="<html>
<p>Fitted to the TZM table (Table 1) of [ARIES]. Table values: 127.5 W/(m.K) at 300 K, 113.0 at 900 K, 103.8 at
1200 K, 94.6 at 1500 K, 67.4 at 2600 K. The fit reproduces them within 0.39 W/(m.K) (0.43 %).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[ARIES]</td>
    <td valign=\"top\">UCSD/ARIES material properties archive, TZM table, <a href=\"https://qedfusion.org/LIB/PROPS/PANOS/moa.html\">https://qedfusion.org/LIB/PROPS/PANOS/moa.html</a>.</td></tr>
</table>
</html>"));
        end thermalConductivity;

        redeclare function extends specificHeatCapacity
          "Specific heat capacity of TZM (pure Mo, cubic fit, 300-2600 K)"
        protected
          Modelica.Units.SI.Temperature Tk "Temperature, clamped to [T_min, T_max] if holdOutsideRange";
        algorithm
          Tk := if holdOutsideRange then min(max(T, T_min), T_max) else T;
          cp := 226.662 + Tk*(0.0991645 + Tk*(-4.7192e-05 + Tk*1.78963e-08));
          annotation (smoothOrder=1, Documentation(info="<html>
<p>TZM is 99.4 wt% Mo, so its specific heat is taken as that of molybdenum (Kopp-Neumann additivity; the 0.5 % Ti
adds about 1 J/(kg.K)). Fit of the Mo values reproduced in [ARIES]:
251 J/(kg.K) at 300 K, 275 at 600 K, 290.7 at 900 K, 308 at 1200 K, 330 at 1500 K. Max deviation of the fit
2.0 J/(kg.K) (0.7 %). NOTE: the TZM table of [ARIES] gives a
nearly flat 272-280 J/(kg.K) between 300 and 900 K, 8 % above Mo at room temperature and 4 % below at 900 K; it is
not used here because it disagrees with both Mo and the manufacturer value at room temperature. Measured TZM data:
Milosevic et al., High Temp.-High Press. 52 (2023) 353 (not open access, not checked).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[ARIES]</td>
    <td valign=\"top\">UCSD/ARIES material properties archive, TZM table, <a href=\"https://qedfusion.org/LIB/PROPS/PANOS/moa.html\">https://qedfusion.org/LIB/PROPS/PANOS/moa.html</a>.</td></tr>
</table>
</html>"));
        end specificHeatCapacity;

        redeclare function extends density "Density of TZM (constant)"
        algorithm
          rho := rho_RT;
          annotation (smoothOrder=1,
            Documentation(info="<html>
<p>Constant room-temperature density <code>rho_RT</code> = 10220 kg/m<sup>3</sup>: the conduction mesh does not deform, so rho V is the mass of the tube.</p>
</html>"));
        end density;
        annotation (Documentation(info="<html>
<p>TZM, Mo-0.5Ti-0.08Zr-0.02C.</p>
<ul>
<li>k(T): cubic fit of the TZM table of [ARIES], 300-2600 K, maximum deviation
0.39 W/(m K);</li>
<li>c<sub>p</sub>(T): pure molybdenum (TZM is 99.4 wt% Mo), cubic fit of the Mo values reproduced in [ARIES];</li>
<li>rho: 10220 kg/m<sup>3</sup>, constant. The thermal expansion (5.1-5.5e-6 1/K up to 1000 K) changes the density by
about 1 % at 900 K, but the conduction mesh does not deform, so a constant density keeps the mass of the tube exact.</li>
</ul>
<p>Outside 300-2600 K k and c<sub>p</sub> are clamped by default (<code>holdOutsideRange</code>).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[ARIES]</td>
    <td valign=\"top\">UCSD/ARIES material properties archive, TZM table, <a href=\"https://qedfusion.org/LIB/PROPS/PANOS/moa.html\">https://qedfusion.org/LIB/PROPS/PANOS/moa.html</a>.</td></tr>
</table>
</html>"));
      end TZM;

      annotation (Documentation(info="<html>
<p>Solid materials for the wall of the heat pipes. Use them through <code>useCladMaterial</code> /
<code>useWickMaterial</code> and the replaceable packages <code>CladMaterial</code> / <code>WickMaterial</code> of the
heat pipes (Components.BaseClasses.PartialHeatPipe), or evaluate a function at a fixed temperature for the constant
parameters (e.g. <code>kclad = Media.Solids.TZM.thermalConductivity(900)</code>). A new material extends
PartialSolidMaterial and redeclares the three functions.</p>
</html>"));
    end Solids;

    annotation (Icon(graphics={
          Rectangle(
            lineColor={200,200,200},
            fillColor={248,248,248},
            fillPattern=FillPattern.HorizontalCylinder,
            extent={{-100,-100},{100,100}},
            radius=25.0),
          Rectangle(
            lineColor={128,128,128},
            extent={{-100,-100},{100,100}},
            radius=25.0),
          Line(
            points={{-76,-80},{-62,-30},{-32,40},{4,66},{48,66},{73,45},{62,-8},
                {48,-50},{38,-80}},
            color={64,64,64},
            smooth=Smooth.Bezier),
          Line(
            points={{-40,20},{68,20}},
            color={175,175,175}),
          Line(
            points={{-40,20},{-44,88},{-44,88}},
            color={175,175,175}),
          Line(
            points={{68,20},{86,-58}},
            color={175,175,175}),
          Line(
            points={{-60,-28},{56,-28}},
            color={175,175,175}),
          Line(
            points={{-60,-28},{-74,84},{-74,84}},
            color={175,175,175}),
          Line(
            points={{56,-28},{70,-80}},
            color={175,175,175}),
          Line(
            points={{-76,-80},{38,-80}},
            color={175,175,175}),
          Line(
            points={{-76,-80},{-94,-16},{-94,-16}},
            color={175,175,175})}),
      Documentation(info="<html>
<p>Property packages used by the heat-pipe components.</p>
<ul>
<li><a href=\"modelica://ATHOS.Media.Sodium\">Sodium</a> and
<a href=\"modelica://ATHOS.Media.Potassium\">Potassium</a>: liquid and saturated-vapour properties of the working fluids,
as plain functions of temperature (and pressure, for the vapour equation of state of the 3-equation core). The two
packages have the same interface, so a heat pipe changes working fluid by redeclaring its <code>Medium</code>;</li>
<li><a href=\"modelica://ATHOS.Media.Solids\">Solids</a>: temperature-dependent properties of the wall materials (TZM)
for the cladding and the wick.</li>
</ul>
<h4>Interface of a working fluid</h4>
<p>A working-fluid package provides the constants <code>Mg</code> (molar mass of the monomer), <code>Tm</code>
(melting temperature, lower clamp of every function), <code>k_solid</code>, <code>rho_solid</code>, <code>c_solid</code>,
<code>H_fus</code> (solid phase and latent heat of fusion, used by the conduction-based heat pipe) and the functions</p>
<ul>
<li><code>SaturationPressure_fun(T)</code>, <code>SaturationTemperature_fun(p)</code>;</li>
<li><code>LiquidDensity_fun</code>, <code>LiquidEnthalpy_fun</code>, <code>LiquidViscosity_fun</code>,
<code>LiquidThermalConductivity_fun</code>, <code>LiquidHeatCapacity_fun</code>, <code>SurfaceTension_fun</code>;</li>
<li><code>VaporDensity_fun</code>, <code>VaporEnthalpy_fun</code>, <code>VaporViscosity_fun</code> (saturated vapour);</li>
<li><code>VaporSoundSpeed_fun</code> (frozen, ideal monatomic gas) and <code>VaporSoundSpeedSat_fun</code> (characteristic
speed of the saturated 2-equation system);</li>
<li>the block <code>VaporEnthalpyDensity_block</code>: density and enthalpy of the vapour at (p, T) with the
quasi-chemical model (monomers, dimers, tetramers), used by the 3-equation vapour core.</li>
</ul>
<p>Every function clamps its temperature to the validity interval of the package. The smooth functions carry
<code>smoothOrder=1</code>; the table-based functions are only continuous and are documented as such.</p>
</html>"));
  end Media;

  // --- Wicks ---
  package Wicks
      "Wick geometry, capillary and transport closures"
    extends Modelica.Icons.Package;

      import SI = Modelica.Units.SI;
      constant Real pi = Modelica.Constants.pi;

      type WickType = enumeration(
          Screen "Wrapped screen against the wall",
          Annular "Wrapped screen with an open liquid annulus",
          ScreenCoveredGrooves "Axial grooves in the wall covered by a distribution screen",
          OpenGrooves "Open axial grooves in the wall, no screen")
        "Type of capillary structure"
        annotation (Documentation(info="<html>
<ul>
<li><code>Screen</code>: wrapped screen against the wall;</li>
<li><code>Annular</code>: wrapped screen with an open liquid annulus between wick and cladding;</li>
<li><code>ScreenCoveredGrooves</code>: axial grooves in the wall covered by a distribution screen;</li>
<li><code>OpenGrooves</code>: open axial grooves in the wall, without screen: the liquid surface in the grooves faces
the vapour directly [C72].</li>
</ul>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
</table>
</html>"));

      type PoreRadiusDefinition = enumeration(
          UserDefined "r_eff = r_eff_user. DEFAULT",
          HalfMeshPitch "r_eff = (w + d)/2 = 1/(2 N): [G] Sec. II with Eq.(1)")
        "Definition of the effective pore radius of the screen"
        annotation (Documentation(info="<html>
<ul>
<li><code>UserDefined</code> (default): r<sub>eff</sub> = <code>r_eff_user</code>;</li>
<li><code>HalfMeshPitch</code>: r<sub>eff</sub> = (w + d)/2 = 1/(2 N), [G] Sec. II with Eq. 1.</li>
</ul>
<p>Not used by <code>OpenGrooves</code>, whose capillary radius is the groove width.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[G]</td>
    <td valign=\"top\">D.P. Guillen, C.G. Turner, <em>Assessment of Screen-Covered Grooved Sodium Heat Pipes for Microreactor Applications</em>, Nuclear Technology 208(8) (2022) 1301-1310. <a href=\"https://doi.org/10.1080/00295450.2021.1977085\">doi:10.1080/00295450.2021.1977085</a></td></tr>
</table>
</html>"));

      type ConductivityModel = enumeration(
          Parallel "eps k_l + (1-eps) k_w. DEFAULT, [C72] Eq.(2.25), [G] Eq.(7)",
          Screen "Wrapped screen (distributed cylinders), [C72] Eq.(2.26)")
        "Effective-conductivity closure of the capillary layer"
        annotation (Documentation(info="<html>
<ul>
<li><code>Parallel</code> (default): eps k<sub>l</sub> + (1 - eps) k<sub>w</sub>, [C72] Eq. 2.25, [G] Eq. 7;</li>
<li><code>Screen</code>: wrapped screen (distributed cylinders), [C72] Eq. 2.26.</li>
</ul>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
<tr><td valign=\"top\">[G]</td>
    <td valign=\"top\">D.P. Guillen, C.G. Turner, <em>Assessment of Screen-Covered Grooved Sodium Heat Pipes for Microreactor Applications</em>, Nuclear Technology 208(8) (2022) 1301-1310. <a href=\"https://doi.org/10.1080/00295450.2021.1977085\">doi:10.1080/00295450.2021.1977085</a></td></tr>
</table>
</html>"));

      type GroovePitchRadius = enumeration(
          Mouth "Pitch at the groove opening ([G] Table II as printed)",
          MidDepth "Pitch at half depth: exact trapezoid area. DEFAULT, [C72] Eq.(3.23), [HT-3220]")
        "Radius at which the circumferential groove pitch is evaluated"
        annotation (Documentation(info="<html>
<ul>
<li><code>Mouth</code>: pitch at the groove opening ([G] Table II as printed);</li>
<li><code>MidDepth</code> (default): pitch at half depth, exact trapezoid area, [C72] Eq. 3.23, [HT-3220].</li>
</ul>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[G]</td>
    <td valign=\"top\">D.P. Guillen, C.G. Turner, <em>Assessment of Screen-Covered Grooved Sodium Heat Pipes for Microreactor Applications</em>, Nuclear Technology 208(8) (2022) 1301-1310. <a href=\"https://doi.org/10.1080/00295450.2021.1977085\">doi:10.1080/00295450.2021.1977085</a></td></tr>
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
<tr><td valign=\"top\">[HT]</td>
    <td valign=\"top\">F.C. Prenger Jr., <em>Heat Pipe Computer Program (HTPIPE) User's Manual</em>, LA-8101-M, Los Alamos Scientific Laboratory, 1979 (cited by FORTRAN label, e.g. [HT-3222]).</td></tr>
</table>
</html>"));

      type GrooveFrictionModel = enumeration(
          Faghri "3 solid walls, screen face free ([G] Eqs.(4)-(6) as printed)",
          ClosedDuct "4 solid walls, screen treated as a wall. DEFAULT for ScreenCoveredGrooves, [C72] Eq.(2.23), [HT-3222]",
          OpenGroove "3 solid walls, free liquid surface. DEFAULT for OpenGrooves, [C72] Eq.(2.22)")
        "Hydraulic treatment of a groove"
        annotation (Documentation(info="<html>
<ul>
<li><code>Faghri</code>: three solid walls, screen face free ([G] Eqs. 4-6 as printed);</li>
<li><code>ClosedDuct</code> (default for <code>ScreenCoveredGrooves</code>): four solid walls, the screen treated as a
wall, [C72] Eq. 2.23, [HT-3222];</li>
<li><code>OpenGroove</code> (default for <code>OpenGrooves</code>): open groove with a free liquid surface (no shear at
the mouth), [C72] Eq. 2.22: K = 5 W<sup>2</sup> D<sup>2</sup>/(18 (W<sup>2</sup> + 4 D<sup>2</sup>)).</li>
</ul>
<p><code>ClosedDuct</code> needs the screen that closes the groove and is not admitted with
<code>OpenGrooves</code>.</p>
<p>[R] Sec. 2.3.4.3 and Ch. 3 state that the screen is put over the grooves precisely to remove the shear on the fourth
face, which points at <code>ClosedDuct</code> for screen-covered grooves; <code>ClosedDuct</code> is also what
reproduces [G] Fig. 8.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[G]</td>
    <td valign=\"top\">D.P. Guillen, C.G. Turner, <em>Assessment of Screen-Covered Grooved Sodium Heat Pipes for Microreactor Applications</em>, Nuclear Technology 208(8) (2022) 1301-1310. <a href=\"https://doi.org/10.1080/00295450.2021.1977085\">doi:10.1080/00295450.2021.1977085</a></td></tr>
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
<tr><td valign=\"top\">[HT]</td>
    <td valign=\"top\">F.C. Prenger Jr., <em>Heat Pipe Computer Program (HTPIPE) User's Manual</em>, LA-8101-M, Los Alamos Scientific Laboratory, 1979 (cited by FORTRAN label, e.g. [HT-3222]).</td></tr>
<tr><td valign=\"top\">[R]</td>
    <td valign=\"top\">D.A. Reay, P.A. Kew, R.J. McGlen, <em>Heat Pipes: Theory, Design and Applications</em>, 6th ed., Butterworth-Heinemann, Oxford, 2014.</td></tr>
</table>
</html>"));
      // --- Geometry record ---
      record WickGeometry
        "Geometry and hydraulic interface of the capillary structure"
        extends Modelica.Icons.Record;
        import SI = Modelica.Units.SI;

        parameter ATHOS.Wicks.WickType wickType=ATHOS.Wicks.WickType.Screen
        "Type of capillary structure";

        // --- Envelope radii, supplied by the heat-pipe component ---
        parameter SI.Radius R_i "Inner radius of the capillary structure (= vapour core radius)";
        parameter SI.Radius R_wick_o "Outer radius of the wick (= R_clad_i if there is no gap)";
        parameter SI.Radius R_clad_i "Inner radius of the cladding";

        // --- Screen ---
        parameter SI.Length t_screen = 0 "Distribution screen thickness";
        parameter Real meshNumber(unit="1/m") = 0
          "Openings per unit length. Only used when poreRadiusDefinition = HalfMeshPitch";
        parameter Real porosity_screen = 0.7
          "VOLUMETRIC porosity of the screen matrix, 1 - pi N d/4 for a single-layer plain weave";
        parameter Real phi_screen = if wickType == ATHOS.Wicks.WickType.OpenGrooves then porosity_groove else porosity_screen
          "SURFACE porosity: open-area fraction of the wick surface (the groove layer for OpenGrooves). Multiplies A_int_prime";
        parameter ATHOS.Wicks.PoreRadiusDefinition poreRadiusDefinition=ATHOS.Wicks.PoreRadiusDefinition.UserDefined
        "Screen pore-radius definition";
        parameter SI.Radius r_eff_user = 20e-6 "Used when poreRadiusDefinition = UserDefined";
        parameter SI.Area K_screen = 1e-10 "Permeability of the screen matrix";
        parameter SI.Length d_wire = 0
          "Wire diameter of the screen; 0: derived from porosity_screen and meshNumber as for a single-layer plain weave,
     d = 4 (1 - porosity_screen)/(pi meshNumber). Used by the entrainment closures";

        // --- Grooves ---
        parameter Integer N_g = 0 "Number of axial grooves";
        parameter SI.Length t_land = 0 "Land (fin) thickness: the metal between two grooves";
        parameter SI.Length D_groove = 0 "Groove depth";
        parameter ATHOS.Wicks.GrooveFrictionModel grooveFriction=
          if wickType == ATHOS.Wicks.WickType.OpenGrooves then ATHOS.Wicks.GrooveFrictionModel.OpenGroove
          else ATHOS.Wicks.GrooveFrictionModel.ClosedDuct
        "Groove hydraulic model";
        parameter ATHOS.Wicks.GroovePitchRadius groovePitchRadius=ATHOS.Wicks.GroovePitchRadius.MidDepth
        "Radius at which the pitch is evaluated";

        // --- Derived: circumferential layout ---
        // Layering: core | screen (t_screen) | grooves (D_groove) | wall.
        final parameter SI.Radius R_groove_mouth =
          if wickType ==ATHOS.Wicks.WickType.ScreenCoveredGrooves          then R_i + t_screen else R_i
          "Radius of the groove opening plane";
        final parameter SI.Radius R_pitch =
          if groovePitchRadius ==ATHOS.Wicks.GroovePitchRadius.MidDepth
          then R_groove_mouth + D_groove/2
          else R_groove_mouth "Radius at which the pitch is evaluated";
        final parameter SI.Length pitch =
          if N_g > 0 then 2*ATHOS.Wicks.pi        *R_pitch/N_g else 0 "Circumferential pitch";
        final parameter SI.Length W_groove = if N_g <= 0 then 0 else pitch - t_land
          "Groove width at R_pitch";
        final parameter Real porosity_groove = if N_g > 0 then W_groove/pitch else 0
          "Void fraction of the grooved layer";

        // --- Derived: groove hydraulics ---
        final parameter SI.Area A_groove = W_groove*D_groove "Area of one groove";
        final parameter SI.Length P_groove =
          if grooveFriction ==ATHOS.Wicks.GrooveFrictionModel.ClosedDuct
          then 2*(W_groove + D_groove) else W_groove + 2*D_groove
          "Sheared perimeter of one groove: 4 walls (ClosedDuct) or 3 walls (Faghri, OpenGroove)";
        final parameter Real fRe_groove = if N_g > 0 then
          ATHOS.Wicks.frictionRectangular(        W_groove/max(D_groove, Modelica.Constants.small))
          else 0 "Poiseuille number of the groove cross-section (not used by OpenGroove)";
        // r_h = 2A/P = D_h/2, the heat-pipe convention, because K = 2 r_h^2/(fRe) is written for
        // it; r_h = A/P would make every groove permeability exactly 4x too small.
        final parameter SI.Length r_h_groove = if N_g > 0 then 2*A_groove/P_groove else 0
          "Groove hydraulic radius D_h/2";
        final parameter SI.Area K_groove = if N_g <= 0 then 0
          elseif grooveFriction == ATHOS.Wicks.GrooveFrictionModel.OpenGroove
          then 5*W_groove^2*D_groove^2/(18*(W_groove^2 + 4*D_groove^2))
          else 2*r_h_groove^2/fRe_groove
          "Permeability of one groove (all grooves are equal): K = 2 r_h^2/fRe = D_h^2/(2 fRe) (Faghri, ClosedDuct);
     K = 5 W^2 D^2/(18 (W^2 + 4 D^2)), [C72] Eq.(2.22) (OpenGroove)";

        // --- Derived: parallel liquid paths ---
        final parameter SI.Area A_annulus =ATHOS.Wicks.pi         *(R_clad_i^2 - R_wick_o^2) "Gap area";
        final parameter SI.Area K_annulus = max(0, R_clad_i - R_wick_o)^2/12
          "Darcy-equivalent permeability of a thin annulus. [R] Eq.(2.35),
       dp_l = 6 mu_l Q l_eff/(pi r_v w^3 rho_l L), is exactly K = w^2/12 - an exact match, not
       an approximation, and [R] states in the same place that the length to use is l_eff of
       Eq.(2.27), which is what liquidPressureDistribution does";
        final parameter SI.Area A_screenLiquid = if wickType == ATHOS.Wicks.WickType.OpenGrooves then 0
          else porosity_screen*ATHOS.Wicks.pi        *
          ((if wickType ==ATHOS.Wicks.WickType.ScreenCoveredGrooves          then R_groove_mouth
            else R_wick_o)^2 - R_i^2) "Liquid area inside the screen matrix (the whole wick for Screen; 0 for OpenGrooves)";
        final parameter SI.Area A_grooves =
          if wickType ==ATHOS.Wicks.WickType.ScreenCoveredGrooves or wickType == ATHOS.Wicks.WickType.OpenGrooves
          then N_g*A_groove else 0
          "Total groove flow area";

        // --- Derived: capillary radius ---
        final parameter SI.Radius r_eff_screen =
          if poreRadiusDefinition ==ATHOS.Wicks.PoreRadiusDefinition.UserDefined          then r_eff_user
          else 1/(2*max(meshNumber, Modelica.Constants.small)) "Screen effective pore radius";
        final parameter SI.Radius r_eff_groove = if N_g > 0 then W_groove else 0
          "Capillary radius of an OPEN groove, R = 2A/(P - W) = W ([C72] Eq.(2.7))";
        // OpenGrooves: the meniscus sits in the groove, R = 2A/(P - W) = W ([C72] Eqs. 2.7, 3.13).
        // [C72] program, NTHP = 3: for a screen-covered groove the capillary radius is the
        // screen's; the same holds for Screen and Annular.
        final parameter SI.Radius r_eff =
          if wickType == ATHOS.Wicks.WickType.OpenGrooves then r_eff_groove else r_eff_screen
          "Effective pore radius driving the capillary pressure";

        // --- Derived: surface sheared by the vapour (entrainment, OperatingLimits) ---
        final parameter SI.Length d_w =
          if d_wire > 0 then d_wire
          elseif meshNumber > 0 then 4*(1 - porosity_screen)/(ATHOS.Wicks.pi              *meshNumber)
          else 0 "Wire diameter used by the entrainment closures";
        final parameter SI.Length w_aperture =
          if wickType == ATHOS.Wicks.WickType.OpenGrooves then W_groove
          elseif meshNumber > 0 then 1/meshNumber - d_w else 2*r_eff_screen
          "Width of the liquid surface seen by the vapour: screen aperture (2 r_eff when the mesh number is not given);
     groove width for OpenGrooves";
        final parameter SI.Length r_hs = w_aperture/2
          "Hydraulic radius of the pore at the vapour-sheared surface, w/2 for a square mesh (entrainment, Chi closure)";
        final parameter SI.Length lambda_HTPIPE = 2*r_eff + d_w
          "Wavelength of the HTPIPE entrainment closure, 2 r_eff + d_wire [HT-1110]";

        // --- Interface exposed to the heat-pipe components ---
        final parameter Real porosity =
          if wickType ==ATHOS.Wicks.WickType.ScreenCoveredGrooves or wickType == ATHOS.Wicks.WickType.OpenGrooves
          then porosity_groove
          else porosity_screen "Volumetric porosity of the capillary layer";
        final parameter SI.Area A_liquid = A_screenLiquid + A_grooves + A_annulus
          "Total liquid flow area (all parallel paths)";
        final parameter Real AK_liquid(unit="m4") =
          A_screenLiquid*K_screen + A_grooves*K_groove + A_annulus*K_annulus
          "PRIMARY hydraulic interface: liquid conductance sum(A_i K_i)";
        final parameter SI.Area K = if A_liquid > 0 then AK_liquid/A_liquid else 0
          "Area-weighted mean permeability, so that A_liquid*K = AK_liquid exactly";
        final parameter Real A_int_prime(unit="m") = phi_screen*ATHOS.Wicks.pi        *(2*R_i)
          "Interfacial area per unit axial length, [H] Eq.(20)";

        // A Modelica record may not contain an equation section: the consistency checks on this
        // record live in the heat-pipe components that instantiate it.
        annotation (Documentation(info="<html>
<p>Complete geometric description of the capillary structure. The heat-pipe components supply the envelope
radii (<code>R_i</code>, <code>R_wick_o</code>, <code>R_clad_i</code>); the user sets the wick type and the fields that
apply to it. Fields that do not apply to the selected <code>wickType</code> are ignored and can be left at 0.</p>
<h4>Inputs</h4>
<ul>
<li>Screen: <code>t_screen</code>, <code>meshNumber</code>, <code>porosity_screen</code> (volumetric porosity of the
matrix, 1 - pi N d/4 for a single-layer plain weave), <code>phi_screen</code> (surface porosity, open-area fraction:
it multiplies <code>A_int_prime</code>), <code>poreRadiusDefinition</code>, <code>r_eff_user</code>,
<code>K_screen</code> (permeability of the matrix), <code>d_wire</code> (0: derived from porosity and mesh number).</li>
<li>Grooves: <code>N_g</code>, <code>t_land</code>, <code>D_groove</code>, <code>grooveFriction</code>,
<code>groovePitchRadius</code>.</li>
</ul>
<p>For <code>OpenGrooves</code> only the groove fields apply (no screen): set <code>t_screen</code> = 0 and choose the
envelope so that the grooves fill the wick layer, D<sub>groove</sub> = R<sub>wick,o</sub> - R<sub>i</sub>.</p>
<h4>Interface used by the components</h4>
<ul>
<li><code>porosity</code>: volumetric porosity of the capillary layer (groove porosity for
<code>ScreenCoveredGrooves</code> and <code>OpenGrooves</code>);</li>
<li><code>A_liquid</code>, <code>AK_liquid</code> = A<sub>screen</sub> K<sub>screen</sub> + A<sub>grooves</sub>
K<sub>groove</sub> + A<sub>annulus</sub> K<sub>annulus</sub> (primary hydraulic interface), <code>K</code> = AK/A;</li>
<li><code>r_eff</code>: effective pore radius driving the capillary pressure: the screen's for <code>Screen</code>,
<code>Annular</code> and <code>ScreenCoveredGrooves</code> ([C72] program, NTHP = 3), the groove width W for
<code>OpenGrooves</code> ([C72] Eqs. 2.7 and 3.13, R = 2A/(P - W) = W);</li>
<li><code>A_int_prime</code> = phi<sub>screen</sub> 2 pi R<sub>i</sub>: interfacial area per unit length, [H] Eq. 20
(<code>phi_screen</code> defaults to the groove porosity for <code>OpenGrooves</code>);</li>
<li><code>d_w</code>, <code>w_aperture</code>, <code>r_hs</code>, <code>lambda_HTPIPE</code>: sheared surface for the
entrainment closures.</li>
</ul>
<h4>Groove hydraulics</h4>
<p>The groove permeability is K<sub>groove</sub> = 2 r<sub>h</sub><sup>2</sup>/fRe with r<sub>h</sub> = 2A/P = D<sub>h</sub>/2,
the heat-pipe convention for which this expression is written (r<sub>h</sub> = A/P would make every groove permeability
exactly 4 times too small). For an open groove (<code>grooveFriction = OpenGroove</code>) it is the closed form of [C72]
Eq. 2.22, K<sub>groove</sub> = 5 W<sup>2</sup> D<sup>2</sup>/(18 (W<sup>2</sup> + 4 D<sup>2</sup>)), obtained with no
shear at the liquid surface; it is the form integrated in [C72] Eq. 3.19b. The annular gap has K<sub>annulus</sub> = w<sup>2</sup>/12: [R] Eq. 2.35,
dp<sub>l</sub> = 6 mu<sub>l</sub> Q l<sub>eff</sub>/(pi r<sub>v</sub> w<sup>3</sup> rho<sub>l</sub> L), is exactly this
value, with the effective length l<sub>eff</sub> of [R] Eq. 2.27 that
<a href=\"modelica://ATHOS.Wicks.liquidPressureDistribution\">liquidPressureDistribution</a> uses.</p>
<p>A Modelica record cannot contain equations: the consistency checks of the record are in the heat-pipe components
that instantiate it. See the package documentation for the source of every closure.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
<tr><td valign=\"top\">[R]</td>
    <td valign=\"top\">D.A. Reay, P.A. Kew, R.J. McGlen, <em>Heat Pipes: Theory, Design and Applications</em>, 6th ed., Butterworth-Heinemann, Oxford, 2014.</td></tr>
<tr><td valign=\"top\">[HT]</td>
    <td valign=\"top\">F.C. Prenger Jr., <em>Heat Pipe Computer Program (HTPIPE) User's Manual</em>, LA-8101-M, Los Alamos Scientific Laboratory, 1979 (cited by FORTRAN label, e.g. [HT-3222]).</td></tr>
</table>
</html>"));
      end WickGeometry;

      // --- Functions ---

      function frictionRectangular
        "Poiseuille number of laminar flow in a rectangular duct"
        extends Modelica.Icons.Function;
        input Real alpha "Aspect ratio (width/depth or its reciprocal)";
        output Real fRe "Poiseuille number";
      protected
        Real a;
      algorithm
        a := min(alpha, 1/max(alpha, Modelica.Constants.eps));
        fRe := 24*(1 - 1.3553*a + 1.9467*a^2 - 1.7012*a^3 + 0.9564*a^4 - 0.2537*a^5);
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns the Poiseuille number f Re of fully developed laminar flow in a rectangular duct of aspect ratio
<code>alpha</code> (width/depth or its reciprocal) [SL]:</p>
<blockquote><pre>
fRe = 24 (1 - 1.3553 a + 1.9467 a^2 - 1.7012 a^3 + 0.9564 a^4 - 0.2537 a^5),   a = min(alpha, 1/alpha)
</pre></blockquote>
<p>[HT-3226] agrees within 0.14 %.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[SL]</td>
    <td valign=\"top\">R.K. Shah, A.L. London, <em>Laminar Flow Forced Convection in Ducts</em>, Advances in Heat Transfer, Supplement 1, Academic Press, New York, 1978.</td></tr>
<tr><td valign=\"top\">[HT]</td>
    <td valign=\"top\">F.C. Prenger Jr., <em>Heat Pipe Computer Program (HTPIPE) User's Manual</em>, LA-8101-M, Los Alamos Scientific Laboratory, 1979 (cited by FORTRAN label, e.g. [HT-3222]).</td></tr>
</table>
</html>"));
      end frictionRectangular;

      function effectiveConductivityScreen
        "Effective conductivity of a liquid-saturated wrapped screen"
        extends Modelica.Icons.Function;
        input SI.ThermalConductivity k_l "Liquid conductivity";
        input SI.ThermalConductivity k_w "Wick matrix conductivity";
        input Real eps "Volumetric porosity";
        output SI.ThermalConductivity k_eff;
      algorithm
        k_eff := k_l*((k_l + k_w) - (1 - eps)*(k_l - k_w))/((k_l + k_w) + (1 - eps)*(k_l - k_w));
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns the effective conductivity of a liquid-saturated wrapped screen, [C72] Eq. 2.26:</p>
<blockquote><pre>
k_eff = k_l ((k_l + k_w) - (1 - eps)(k_l - k_w))/((k_l + k_w) + (1 - eps)(k_l - k_w))
</pre></blockquote>
<p><code>eps</code> is the volumetric porosity of the matrix, not the open-area fraction.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
</table>
</html>"));
      end effectiveConductivityScreen;

      function effectiveConductivityParallel
        "Effective conductivity as a volume-weighted parallel mixture"
        extends Modelica.Icons.Function;
        input SI.ThermalConductivity k_l;
        input SI.ThermalConductivity k_w;
        input Real eps;
        output SI.ThermalConductivity k_eff;
      algorithm
        k_eff := eps*k_l + (1 - eps)*k_w;
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns <code>k_eff = eps k_l + (1 - eps) k_w</code>, [C72] Eq. 2.25, [G] Eq. 7, [H] Eq. 9. It is the
default closure of the components.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
<tr><td valign=\"top\">[G]</td>
    <td valign=\"top\">D.P. Guillen, C.G. Turner, <em>Assessment of Screen-Covered Grooved Sodium Heat Pipes for Microreactor Applications</em>, Nuclear Technology 208(8) (2022) 1301-1310. <a href=\"https://doi.org/10.1080/00295450.2021.1977085\">doi:10.1080/00295450.2021.1977085</a></td></tr>
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
</table>
</html>"));
      end effectiveConductivityParallel;

      function wickConductivity
        "Effective radial conductivity of the capillary layer"
        extends Modelica.Icons.Function;
        input ATHOS.Wicks.WickGeometry w;
        input SI.ThermalConductivity k_l;
        input SI.ThermalConductivity k_w;
        // NB: the input is condModel, NOT model - 'model' is a Modelica keyword.
        input ATHOS.Wicks.ConductivityModel condModel=ATHOS.Wicks.ConductivityModel.Parallel;
        output SI.ThermalConductivity k_eff;
      algorithm
      if condModel == ATHOS.Wicks.ConductivityModel.Parallel then
          k_eff := effectiveConductivityParallel(k_l, k_w, w.porosity);
        else
          // porosity_screen, NOT porosity: on a composite wick the latter is the GROOVE porosity.
          k_eff := effectiveConductivityScreen(k_l, k_w, w.porosity_screen);
        end if;
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Single entry point for the effective conductivity of the liquid-saturated capillary layer: it calls
<a href=\"modelica://ATHOS.Wicks.effectiveConductivityParallel\">effectiveConductivityParallel</a> with the record
porosity, or <a href=\"modelica://ATHOS.Wicks.effectiveConductivityScreen\">effectiveConductivityScreen</a> with the
screen porosity (on a composite wick <code>porosity</code> is the groove porosity), according to
<code>condModel</code>.</p>
</html>"));
      end wickConductivity;

      // --- Capillary limit ([H] Eqs. 28-35) ---

      function liquidPressureDistribution
        "Liquid pressure distribution and capillary demand of the wick"
        extends Modelica.Icons.Function;
        input Integer n "Number of axial cells";
        input SI.Length dx[n] "Axial cell widths (may be non-uniform)";
        input SI.Pressure p_v[n] "Vapour pressure distribution";
        input SI.Power Qdot[n] "Cumulative axial heat rate at each cell";
        input ATHOS.Wicks.WickGeometry wick
        "Supplies A_liquid, AK_liquid, r_eff";
        input SI.DynamicViscosity mu_l;
        input SI.Density rho_l;
        input SI.SpecificEnthalpy h_lv;
        input SI.SurfaceTension sigma_l;
        input SI.Acceleration g_x = 0 "Gravity along +x (evaporator -> condenser)";
        output SI.Pressure p_l[n] "Liquid pressure distribution";
        output Real dpdx[n](each unit="Pa/m") "Liquid pressure gradient";
        output SI.Velocity u_l[n] "Liquid velocity (positive towards the evaporator)";
        output SI.Pressure dp_cap_max "2 sigma/r_eff";
        output SI.Pressure dp_demand "max(p_v - p_l)";
        output Integer jWet "Index of the wet point";
        output SI.Length x_wet "Axial coordinate of the wet point";
      protected
        Boolean inContact "Still inside the contiguous contact region, scanning upstream";
      algorithm
        // dp_l/dx > 0: the liquid pressure rises towards the condenser, which drives the return.
        for j in 1:n loop
          u_l[j] := Qdot[j]/(h_lv*rho_l*wick.A_liquid);
          dpdx[j] := mu_l*Qdot[j]/(h_lv*rho_l*wick.AK_liquid) + rho_l*g_x;
        end for;

        // Anchor p_l = p_v at the condenser end cap and sweep upstream, clamping to p_v: a convex
        // meniscus is unstable, so the liquid pressure tracks the vapour pressure instead of
        // exceeding it (the condenser inertial recovery).
        p_l[n] := p_v[n];
        for j in n - 1:-1:1 loop
          // Trapezoid over the distance between the CELL CENTRES, 0.5*(dx[j] + dx[j+1]), valid on a
          // non-uniform mesh.
          p_l[j] := min(p_l[j + 1] - 0.25*(dpdx[j] + dpdx[j + 1])*(dx[j] + dx[j + 1]), p_v[j]);
        end for;

        // Wet point = the most UPSTREAM station of the CONTIGUOUS contact region that starts at
        // the condenser end cap. Scanning the whole domain instead would let an isolated clamped
        // cell in the evaporator move the reported wet point there.
        jWet := n;
        inContact := true;
        for k in 1:n - 1 loop
          if inContact then
            if p_v[n - k] - p_l[n - k] <= 1e-9*max(abs(p_v[n - k]), 1) then
              jWet := n - k;
            else
              inContact := false;
            end if;
          end if;
        end for;

        x_wet := 0;
        for j in 1:jWet loop
          x_wet := x_wet + (if j == jWet then dx[j]/2 else dx[j]);
        end for;

        dp_cap_max := 2*sigma_l/wick.r_eff;
        dp_demand := max(p_v[j] - p_l[j] for j in 1:n);
        annotation (Documentation(info="<html>
<p>Computes the liquid pressure along the wick and the capillary demand, after [H] Sec. 2.6, generalised to a
non-uniform axial mesh and to any wick type.</p>
<ol>
<li>Darcy gradient in every cell, driven by the cumulative axial heat rate <code>Qdot</code>:
<blockquote><pre>
dp_l/dx = mu_l Qdot/(h_lv rho_l AK_liquid) + rho_l g_x,     u_l = Qdot/(h_lv rho_l A_liquid)
</pre></blockquote></li>
<li>Anchor p<sub>l</sub> = p<sub>v</sub> at the condenser end cap and integrate upstream with the trapezoidal rule over
the distance between cell centres, clamping p<sub>l</sub> &le; p<sub>v</sub> (a convex meniscus is unstable, so the
liquid pressure follows the vapour pressure in the inertial recovery of the condenser).</li>
<li>Wet point: the most upstream cell of the contiguous contact region (p<sub>l</sub> = p<sub>v</sub>) that starts at the
condenser end cap.</li>
<li>Capillary capacity 2 sigma/r<sub>eff</sub> and demand max(p<sub>v</sub> - p<sub>l</sub>).</li>
</ol>
<p>The heat pipes use the variant with the wet point anchored at a given cell,
<a href=\"modelica://ATHOS.Components.Numerics.liquidPressureAnchored\">Components.Numerics.liquidPressureAnchored</a>,
which is identical for an anchor at the last cell.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
</table>
</html>"));
      end liquidPressureDistribution;

      function dryoutFactor
        "Smooth 0-1 multiplier of the interfacial transfer in a drying evaporator"
        extends Modelica.Icons.Function;
        input SI.Mass M "Current liquid mass in the evaporator";
        input SI.Mass M_max "Liquid mass that exactly fills the evaporator wick";
        input Real frac = 0.02 "Fraction of M_max over which the transfer is faded out";
        output Real f "1 when wet, 0 when dry";
      protected
        Real xi;
      algorithm
        xi := M/max(frac*M_max, Modelica.Constants.small);
        if xi <= 0 then
          f := 0;
        elseif xi >= 1 then
          f := 1;
        else
          f := xi*xi*(3 - 2*xi);
        end if;
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns 1 when the evaporator is wet and 0 when its liquid inventory <code>M</code> vanishes, with the C1 ramp
f = 3 xi<sup>2</sup> - 2 xi<sup>3</sup>, xi = M/(frac M<sub>max</sub>), over the last fraction <code>frac</code> of the
inventory that fills the wick (<code>M_max</code>). No state event and no derivative jump. Used by the heat pipes with
<code>capillaryFeedback = true</code>.</p>
</html>"));
      end dryoutFactor;

      annotation (Documentation(info="<html>
<p>Capillary structures of the heat pipes. One record,
<a href=\"modelica://ATHOS.Wicks.WickGeometry\">WickGeometry</a>, describes four wick types (<code>Screen</code>,
<code>Annular</code>, <code>ScreenCoveredGrooves</code>, <code>OpenGrooves</code>, see
<a href=\"modelica://ATHOS.Wicks.WickType\">WickType</a>),
so that a heat pipe changes wick without touching the conservation equations. The functions of the package compute the
groove friction, the effective conductivity of the liquid-saturated layer, the liquid pressure distribution of the
capillary limit and the dry-out factor.</p>
<h4>Where the wick enters the components</h4>
<ul>
<li><code>porosity</code> and the effective conductivity (<a href=\"modelica://ATHOS.Wicks.wickConductivity\">wickConductivity</a>):
energy equation and 2D conduction of the wall;</li>
<li><code>A_int_prime</code>: interfacial mass, momentum and energy sources of the vapour cores ([H] Eq. 20);</li>
<li><code>r_eff</code>, <code>AK_liquid</code>, <code>A_liquid</code>: capillary limit
(<a href=\"modelica://ATHOS.Wicks.liquidPressureDistribution\">liquidPressureDistribution</a>);</li>
<li><code>w_aperture</code>, <code>r_hs</code>, <code>lambda_HTPIPE</code>: characteristic length of the entrainment
closures of <a href=\"modelica://ATHOS.OperatingLimits\">OperatingLimits</a>.</li>
</ul>
<p>The liquid paths (screen matrix, grooves, annular gap) are summed in parallel through the conductance
<code>AK_liquid</code> = sum(A<sub>i</sub> K<sub>i</sub>), so a composite wick needs no special case. Switching to a
grooved wick changes the energy equations only through the porosity and the effective conductivity; its real effect
is on the capillary limit.</p>
<h4>Groove layout</h4>
<p>Layering from the axis: vapour core | screen (<code>t_screen</code>) | grooves (<code>D_groove</code>) | wall;
for <code>OpenGrooves</code> there is no screen: vapour core | grooves | wall.
Circumferential primitive: <code>t_land</code> (fin thickness); pitch = 2 pi R<sub>pitch</sub>/N<sub>g</sub>,
W<sub>groove</sub> = pitch - t<sub>land</sub>.</p>
<h4>Provenance of the closures</h4>
<p>Every closure has a literature source, except the entrainment length of open grooves (last row).</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Closure</th><th>Form</th><th>Source</th></tr>
<tr><td>K_groove, ClosedDuct</td><td>2 r<sub>h</sub><sup>2</sup>/fRe, r<sub>h</sub> = 2A/P, 4 walls</td>
    <td>[HT-3222], [HT-355]; confirmed by [C72] Eq. 2.23 (covered groove, -1.2 % at W/D = 1) and by [R] Ch. 4
    (McAdams, 0.3-0.6 %)</td></tr>
<tr><td>K_groove, Faghri</td><td>same with 3 walls</td>
    <td>[G] Eqs. 4-6 as printed; [C72] Eq. 2.22 for an open groove is the mirror-image duct and is 11-13 % lower at
    W/D = 1</td></tr>
<tr><td>K_groove, OpenGroove</td><td>5 W<sup>2</sup> D<sup>2</sup>/(18 (W<sup>2</sup> + 4 D<sup>2</sup>)), free
    liquid surface</td><td>[C72] Eq. 2.22 (Galerkin solution), integrated in Eq. 3.19b</td></tr>
<tr><td>frictionRectangular</td><td>polynomial fRe(aspect ratio)</td><td>[SL]; [HT-3226] agrees to 0.14 %</td></tr>
<tr><td>pitch at MidDepth</td><td>R<sub>pitch</sub> = R<sub>mouth</sub> + D/2</td>
    <td>[HT-3220]; [C72] Eq. 3.23 evaluates the groove porosity at the mean radius</td></tr>
<tr><td>porosity_groove</td><td>W/pitch</td><td>[G] Eq. 3 read with S = land; [C72] Eq. 3.23</td></tr>
<tr><td>K_annulus</td><td>w<sup>2</sup>/12</td><td>[R] Eq. 2.35; [C72] p. 16 (c = 12, annulus)</td></tr>
<tr><td>r_eff, ScreenCoveredGrooves</td><td>screen pore radius</td><td>[C72] program, NTHP = 3 (RE = 2 AREA/PERI)</td></tr>
<tr><td>r_eff, OpenGrooves (r_eff_groove)</td><td>W</td><td>[C72] Eqs. 2.7, 3.13 and program NTHP = 2; [G] Eq. 9</td></tr>
<tr><td>effective conductivity, OpenGrooves</td><td>Parallel with the groove porosity</td><td>[C72] Eq. 2.25 with
    3.23 (\"by Eq. (2.25) for the groove wicks\")</td></tr>
<tr><td>effectiveConductivityScreen</td><td>wrapped screen</td><td>[C72] Eq. 2.26</td></tr>
<tr><td>effectiveConductivityParallel</td><td>eps k<sub>l</sub> + (1 - eps) k<sub>w</sub></td>
    <td>[C72] Eq. 2.25 with 3.23; [G] Eq. 7; [H] Eq. 9</td></tr>
<tr><td>liquidPressureDistribution</td><td>Darcy, wet point at the condenser end</td><td>[H] Sec. 2.6</td></tr>
<tr><td>w_aperture, r_hs, lambda_HTPIPE</td><td>sheared surface of the entrainment criterion</td>
    <td>a = 2 r<sub>h,s</sub> = w as reported by [F] and [SKT] Eq. 8; lambda = 2 r<sub>eff</sub> + d<sub>wire</sub>
    [HT-1110]</td></tr>
<tr><td>w_aperture, OpenGrooves</td><td>groove width W</td><td>no source: [C72] Eq. 3.10 and [R] Sec. 2.3.6 leave the
    characteristic length of the Weber criterion empirical (\"dependent upon the wick structures\"); W is the width
    of the liquid surface, as the aperture of a screen. Treat Q_entrainment of an open-groove wick as an estimate</td></tr>
</table>
<p>The permeability of the screen matrix, <code>K_screen</code>, is an input of the record; it can be computed, for example, with the
Blake-Kozeny relation (constant 122, [F]; [R] Eq. 2.33 gives 150 for packed spheres).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
<tr><td valign=\"top\">[G]</td>
    <td valign=\"top\">D.P. Guillen, C.G. Turner, <em>Assessment of Screen-Covered Grooved Sodium Heat Pipes for Microreactor Applications</em>, Nuclear Technology 208(8) (2022) 1301-1310. <a href=\"https://doi.org/10.1080/00295450.2021.1977085\">doi:10.1080/00295450.2021.1977085</a></td></tr>
<tr><td valign=\"top\">[HT]</td>
    <td valign=\"top\">F.C. Prenger Jr., <em>Heat Pipe Computer Program (HTPIPE) User's Manual</em>, LA-8101-M, Los Alamos Scientific Laboratory, 1979 (cited by FORTRAN label, e.g. [HT-3222]).</td></tr>
<tr><td valign=\"top\">[R]</td>
    <td valign=\"top\">D.A. Reay, P.A. Kew, R.J. McGlen, <em>Heat Pipes: Theory, Design and Applications</em>, 6th ed., Butterworth-Heinemann, Oxford, 2014.</td></tr>
<tr><td valign=\"top\">[SL]</td>
    <td valign=\"top\">R.K. Shah, A.L. London, <em>Laminar Flow Forced Convection in Ducts</em>, Advances in Heat Transfer, Supplement 1, Academic Press, New York, 1978.</td></tr>
<tr><td valign=\"top\">[F]</td>
    <td valign=\"top\">A. Faghri, <em>Heat Pipe Science and Technology</em>, 2nd ed., Global Digital Press, 2016.</td></tr>
<tr><td valign=\"top\">[SKT]</td>
    <td valign=\"top\">J.E. Hansel, R.A. Berry, D. Andrs, R.C. Martineau, <em>Sockeye Theory Manual</em>, INL/EXT-19-54395, Idaho National Laboratory, 2020.</td></tr>
</table>
</html>"));
  end Wicks;

  // --- Operating limits ---
  package OperatingLimits
    "Operating limits: analytic estimates, local indicators and the limit monitor"

    import SI = Modelica.Units.SI;
    constant Real pi = Modelica.Constants.pi;

    type EntrainmentClosure = enumeration(
        Chi "We = rho_v u^2 a/sigma = 1 with a = 2 r_h,s, the aperture w of a square mesh ([C72], [F], [SKT] Eq. 8)",
        HTPIPE "We = rho_v u^2 lambda/(2 pi sigma) = 1 with lambda = 2 r_eff + d_wire ([HT-1110])")
      "Characteristic length of the entrainment criterion"
      annotation (Documentation(info="<html>
<p>Length a of the entrainment criterion We = rho<sub>v</sub> u<sup>2</sup> a/sigma = 1:</p>
<ul>
<li><code>Chi</code>: a = 2 r<sub>h,s</sub>, the aperture w of a square mesh ([C72], [F], [SKT] Eq. 8);</li>
<li><code>HTPIPE</code>: a = lambda/(2 pi), lambda = 2 r<sub>eff</sub> + d<sub>wire</sub> ([HT-1110]).</li>
</ul>
<p>The HTPIPE closure gives a limit 1.5-2 times higher for the usual screens; the Chi closure is the conservative one.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
<tr><td valign=\"top\">[F]</td>
    <td valign=\"top\">A. Faghri, <em>Heat Pipe Science and Technology</em>, 2nd ed., Global Digital Press, 2016.</td></tr>
<tr><td valign=\"top\">[SKT]</td>
    <td valign=\"top\">J.E. Hansel, R.A. Berry, D. Andrs, R.C. Martineau, <em>Sockeye Theory Manual</em>, INL/EXT-19-54395, Idaho National Laboratory, 2020.</td></tr>
<tr><td valign=\"top\">[HT]</td>
    <td valign=\"top\">F.C. Prenger Jr., <em>Heat Pipe Computer Program (HTPIPE) User's Manual</em>, LA-8101-M, Los Alamos Scientific Laboratory, 1979 (cited by FORTRAN label, e.g. [HT-3222]).</td></tr>
</table>
</html>"));

    type SoundSpeed = enumeration(
        Saturated "Characteristic speed of the saturated 2-equation system (Medium.VaporSoundSpeedSat_fun)",
        Frozen "Frozen ideal-gas sound speed (Medium.VaporSoundSpeed_fun), compressible 3-equation core")
      "Sound speed of the local Mach number"
      annotation (Documentation(info="<html>
<ul>
<li><code>Saturated</code>: characteristic speed of the saturated 2-equation system
(<code>Medium.VaporSoundSpeedSat_fun</code>), used by the 2-equation heat pipe;</li>
<li><code>Frozen</code>: frozen ideal-gas sound speed (<code>Medium.VaporSoundSpeed_fun</code>), used by the
compressible 3-equation heat pipe.</li>
</ul>
</html>"));

    package Analytic
      "Closed-form steady estimates of the operating limits"
      extends Modelica.Icons.FunctionsPackage;

      function capillary
        "Capillary limit from the steady pressure balance"
        extends Modelica.Icons.Function;
        input SI.SurfaceTension sigma "Surface tension";
        input SI.Radius r_eff "Effective pore radius of the wick";
        input SI.Density rho_l "Liquid density";
        input SI.DynamicViscosity mu_l "Liquid dynamic viscosity";
        input Real AK_liquid(unit="m4") "Liquid hydraulic conductance sum(A_i K_i) of the wick (Wicks.WickGeometry)";
        input SI.SpecificEnthalpy h_lv "Latent heat of vaporization";
        input SI.Density rho_v "Vapour density";
        input SI.DynamicViscosity mu_v "Vapour dynamic viscosity";
        input SI.Area A_v "Vapour flow area (circular core)";
        input SI.Length L_ev "Evaporator length";
        input SI.Length L_ad "Adiabatic length";
        input SI.Length L_con "Condenser length";
        input SI.Acceleration g_x = 0
          "Gravity along +x (evaporator -> condenser): negative with the evaporator below, where it assists the return";
        input Real AR = 0
          "Velocity-profile factor of the evaporator momentum flux ([HT-510]: 1.234 laminar, 2.2 turbulent); 0 = linear form of [C]";
        output SI.Power Q "Capillary limit (0 if gravity alone exceeds the capillary head)";
      protected
        SI.Length L_eff = L_ad + (L_ev + L_con)/2 "Effective length, exact for uniform heating and cooling ([HT-120], [C])";
        SI.Pressure dp_avail "Available head: capillary minus adverse gravity";
        Real c1(unit="Pa/W") "Linear coefficient: liquid Darcy plus vapour Hagen-Poiseuille";
        Real c2(unit="Pa/W2") "Quadratic coefficient: momentum flux at the evaporator exit";
      algorithm
        dp_avail := 2*sigma/r_eff - rho_l*g_x*(L_ev + L_ad + L_con);
        c1 := (mu_l*L_eff/(rho_l*AK_liquid) + 8*pi*mu_v*L_eff/(rho_v*A_v^2))/h_lv;
        c2 := AR/(h_lv^2*A_v^2*rho_v);
        if dp_avail <= 0 then
          Q := 0;
        elseif AR <= 0 then
          Q := dp_avail/c1;
        else
          Q := (-c1 + sqrt(c1^2 + 4*c2*dp_avail))/(2*c2);
        end if;
        annotation (Documentation(info="<html>
<p>Steady balance of [C] (verbatim in arXiv:2411.11518 Eq. 4), axial gravity only:
2&sigma;/r_eff - &rho;_l g_x L = (F_l + F_v) L_eff Q, with the liquid term written as Darcy on the conductance of the
wick record, F_l = &mu;_l/(&rho;_l A K h_lv) ([HT-355] is the same with K = 2 r_h^2/fRe), and the vapour term as
laminar Hagen-Poiseuille in a circular core, F_v = 8&pi;&mu;_v/(&rho;_v A_v^2 h_lv) ([HT-400]). With AR &gt; 0 the
evaporator momentum flux AR (Q/(h_lv A_v))^2/&rho;_v of [HT-510] makes the balance quadratic. L_eff = L_a + (L_e + L_c)/2
for both phases, as in [C]. Incompressible vapour: below
Mach 0.1 the error is under 1 %.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[C]</td>
    <td valign=\"top\">S.W. Chi, <em>Heat Pipe Theory and Practice: A Sourcebook</em>, Hemisphere, Washington, 1976.</td></tr>
<tr><td valign=\"top\">[HT]</td>
    <td valign=\"top\">F.C. Prenger Jr., <em>Heat Pipe Computer Program (HTPIPE) User's Manual</em>, LA-8101-M, Los Alamos Scientific Laboratory, 1979 (cited by FORTRAN label, e.g. [HT-3222]).</td></tr>
</table>
</html>"));
      end capillary;

      function sonicLevy
        "Sonic limit of Levy (stagnation conditions)"
        extends Modelica.Icons.Function;
        input SI.Area A_v "Vapour flow area";
        input SI.Density rho_v "Stagnation vapour density";
        input SI.SpecificEnthalpy h_lv "Latent heat of vaporization";
        input SI.Velocity c0 "Stagnation (frozen) sound speed sqrt(gamma R T/M)";
        input Real gamma = 5.0/3.0 "Ratio of specific heats";
        output SI.Power Q "Sonic limit";
      algorithm
        Q := A_v*rho_v*h_lv*c0/sqrt(2*(gamma + 1));
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns the sonic (choking) limit of Levy with stagnation conditions at the evaporator end cap,
[C72] Eq. 3.9:</p>
<blockquote><pre>
Q = A_v rho_v h_lv c0/sqrt(2 (gamma + 1))
</pre></blockquote>
<p>with c0 the stagnation (frozen) sound speed sqrt(gamma R T/M).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
</table>
</html>"));
      end sonicLevy;

      function sonicBusse
        "Sonic limit of Busse"
        extends Modelica.Icons.Function;
        input SI.Area A_v "Vapour flow area";
        input SI.SpecificEnthalpy h_lv "Latent heat of vaporization";
        input SI.Density rho_v "Vapour density at the evaporator end";
        input SI.Pressure p_v "Vapour pressure at the evaporator end";
        output SI.Power Q "Sonic limit";
      algorithm
        Q := 0.474*A_v*h_lv*sqrt(rho_v*p_v);
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns the sonic limit of Busse at the evaporator-end conditions, [R] Eq. 2.96:</p>
<blockquote><pre>
Q = 0.474 A_v h_lv sqrt(rho_v p_v)
</pre></blockquote>
<p>For an ideal monatomic vapour it equals 0.474 sqrt(2 (gamma + 1)/gamma) = 0.85 times
<a href=\"modelica://ATHOS.OperatingLimits.Analytic.sonicLevy\">sonicLevy</a>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[R]</td>
    <td valign=\"top\">D.A. Reay, P.A. Kew, R.J. McGlen, <em>Heat Pipes: Theory, Design and Applications</em>, 6th ed., Butterworth-Heinemann, Oxford, 2014.</td></tr>
</table>
</html>"));
      end sonicBusse;

      function entrainment
        "Entrainment limit at We = 1 with the length of the wick record"
        extends Modelica.Icons.Function;
        input SI.Area A_v "Vapour flow area";
        input SI.SpecificEnthalpy h_lv "Latent heat of vaporization";
        input SI.SurfaceTension sigma "Surface tension";
        input SI.Density rho_v "Vapour density";
        input ATHOS.Wicks.WickGeometry wick
          "Wick record: supplies the length of the sheared surface";
        input ATHOS.OperatingLimits.EntrainmentClosure closure=ATHOS.OperatingLimits.EntrainmentClosure.Chi
          "Entrainment closure";
        output SI.Power Q "Entrainment limit";
      algorithm
        Q := A_v*h_lv*sqrt(sigma*rho_v/
          ATHOS.OperatingLimits.Indicators.entrainmentLength(wick, closure));
        annotation (Documentation(info="<html>
<p>Returns Q = A<sub>v</sub> h<sub>lv</sub> sqrt(sigma rho<sub>v</sub>/a), with a from
<a href=\"modelica://ATHOS.OperatingLimits.Indicators.entrainmentLength\">Indicators.entrainmentLength</a>.</p>
<p>We = &rho;_v u^2 a/&sigma; = 1 gives u = sqrt(&sigma;/(&rho;_v a)) and Q = &rho;_v u A_v h_lv. Chi closure, a = 2 r_h,s
= w (screen aperture): [C72] Eqs. 2.60, 3.10-3.12 leave a empirical, [F] reports a = 2 r_h,s, [SKT] Eq. 8 the same with
D_h,pore. HTPIPE closure, a = &lambda;/(2&pi;), &lambda; = 2 r_eff + d_wire ([HT-1110]): 1.5-2 times higher for the
usual screens; the Chi closure is the conservative one. The same length is used by Indicators.weber, so We = 1 on the
solved field and this estimate refer to the same criterion.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
<tr><td valign=\"top\">[F]</td>
    <td valign=\"top\">A. Faghri, <em>Heat Pipe Science and Technology</em>, 2nd ed., Global Digital Press, 2016.</td></tr>
<tr><td valign=\"top\">[SKT]</td>
    <td valign=\"top\">J.E. Hansel, R.A. Berry, D. Andrs, R.C. Martineau, <em>Sockeye Theory Manual</em>, INL/EXT-19-54395, Idaho National Laboratory, 2020.</td></tr>
<tr><td valign=\"top\">[HT]</td>
    <td valign=\"top\">F.C. Prenger Jr., <em>Heat Pipe Computer Program (HTPIPE) User's Manual</em>, LA-8101-M, Los Alamos Scientific Laboratory, 1979 (cited by FORTRAN label, e.g. [HT-3222]).</td></tr>
</table>
</html>"));
      end entrainment;

      function viscous
        "Viscous (vapour-pressure) limit of Busse"
        extends Modelica.Icons.Function;
        input SI.Area A_v "Vapour flow area";
        input SI.Radius r_v "Vapour core radius";
        input SI.SpecificEnthalpy h_lv "Latent heat of vaporization";
        input SI.Density rho_v "Vapour density at the evaporator end";
        input SI.Pressure p_v "Vapour pressure at the evaporator end";
        input SI.DynamicViscosity mu_v "Vapour dynamic viscosity";
        input SI.Length L_eff "Effective length L_a + (L_e + L_c)/2";
        output SI.Power Q "Viscous limit";
      algorithm
        Q := A_v*r_v^2*h_lv*rho_v*p_v/(16*mu_v*L_eff);
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns the viscous limit of Busse at the evaporator-end conditions, [R] Eqs. 2.95 and 2.102:</p>
<blockquote><pre>
Q = A_v r_v^2 h_lv rho_v p_v/(16 mu_v L_eff),     L_eff = L_a + (L_e + L_c)/2
</pre></blockquote>
<p>The vapour pressure falls to zero at the condenser end; it is the relevant limit at low temperature. No component
flags it with an indicator.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[R]</td>
    <td valign=\"top\">D.A. Reay, P.A. Kew, R.J. McGlen, <em>Heat Pipes: Theory, Design and Applications</em>, 6th ed., Butterworth-Heinemann, Oxford, 2014.</td></tr>
</table>
</html>"));
      end viscous;

      function boiling
        "Boiling limit of the liquid-saturated wick"
        extends Modelica.Icons.Function;
        input SI.Length L_ev "Evaporator length";
        input SI.ThermalConductivity k_eff "Effective conductivity of the liquid-saturated wick";
        input SI.Temperature T_v "Vapour (saturation) temperature";
        input SI.SurfaceTension sigma "Surface tension";
        input SI.SpecificEnthalpy h_lv "Latent heat of vaporization";
        input SI.Density rho_v "Vapour density";
        input SI.Radius r_o "Outer radius of the liquid region (inner radius of the cladding)";
        input SI.Radius r_i "Inner radius of the liquid region (vapour core)";
        input SI.Radius r_nucl "Radius of the nucleation site";
        input SI.Radius r_eff "Effective pore radius of the wick";
        output SI.Power Q "Boiling limit";
      algorithm
        Q := 2*pi*L_ev*k_eff*T_v/(h_lv*rho_v*Modelica.Math.log(r_o/r_i))*(2*sigma/r_nucl - 2*sigma/r_eff);
        annotation (smoothOrder=1, Documentation(info="<html>
<p>Returns the boiling limit: radial conduction through the liquid-saturated wick (log shell)
against the superheat that activates a nucleus of radius r<sub>n</sub>, reduced by the capillary depression:</p>
<blockquote><pre>
Q = 2 pi L_e k_eff T_v/(h_lv rho_v ln(r_o/r_i)) (2 sigma/r_n - 2 sigma/r_eff)
</pre></blockquote>
<p>Laplace on a spherical nucleus, 2&sigma;/r_n ([C72] Eq. 2.45); Clausius-Clapeyron with &rho;_v &lt;&lt; &rho;_l,
&Delta;T = 2&sigma;T_v/(r_n &rho;_v h_lv) ([C72] Eq. 2.46); radial conduction through a cylindrical shell,
&Delta;T = Q ln(r_o/r_i)/(2&pi; k_eff L_e) ([P94]; [C72] Eq. 3.22 is its thin-shell form). The term -2&sigma;/r_eff
(liquid depressed by the capillary pump) is derived, not cited, and lowers Q by r_n/r_eff (&lt; 3 % in the cases
checked). Q is proportional to 1/r_n, and the literature values of r_n do not agree: [P94] gives 0.254 &mu;m, [C72] gives none and states that it must be found
empirically.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
<tr><td valign=\"top\">[P94]</td>
    <td valign=\"top\">G.P. Peterson, <em>An Introduction to Heat Pipes: Modeling, Testing, and Applications</em>, Wiley, New York, 1994.</td></tr>
</table>
</html>"));
      end boiling;
      annotation (Documentation(info="<html>
<p>Closed-form steady estimates of the operating limits, with uniform properties evaluated at one temperature
(the caller chooses it: <a href=\"modelica://ATHOS.OperatingLimits.LimitMonitor\">LimitMonitor</a> uses its
<code>T_ref</code>, the conduction-based heat pipe the evaporator-end vapour temperature).</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Function</th><th>Limit</th><th>Source</th></tr>
<tr><td>capillary</td><td>pressure balance with optional momentum term</td><td>[C], [HT]</td></tr>
<tr><td>sonicLevy</td><td>choking at the evaporator exit</td><td>[C72] Eq. 3.9</td></tr>
<tr><td>sonicBusse</td><td>choking, Busse form</td><td>[R] Eq. 2.96</td></tr>
<tr><td>entrainment</td><td>We = 1 with the length of the wick record</td><td>[C72], [F], [SKT], [HT]</td></tr>
<tr><td>viscous</td><td>vapour pressure falling to zero at the condenser end</td><td>[R] Eqs. 2.95, 2.102</td></tr>
<tr><td>boiling</td><td>nucleation in the wick</td><td>[C72] Eqs. 2.45-2.46, [P94]</td></tr>
</table>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[C]</td>
    <td valign=\"top\">S.W. Chi, <em>Heat Pipe Theory and Practice: A Sourcebook</em>, Hemisphere, Washington, 1976.</td></tr>
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
<tr><td valign=\"top\">[R]</td>
    <td valign=\"top\">D.A. Reay, P.A. Kew, R.J. McGlen, <em>Heat Pipes: Theory, Design and Applications</em>, 6th ed., Butterworth-Heinemann, Oxford, 2014.</td></tr>
<tr><td valign=\"top\">[F]</td>
    <td valign=\"top\">A. Faghri, <em>Heat Pipe Science and Technology</em>, 2nd ed., Global Digital Press, 2016.</td></tr>
<tr><td valign=\"top\">[SKT]</td>
    <td valign=\"top\">J.E. Hansel, R.A. Berry, D. Andrs, R.C. Martineau, <em>Sockeye Theory Manual</em>, INL/EXT-19-54395, Idaho National Laboratory, 2020.</td></tr>
<tr><td valign=\"top\">[HT]</td>
    <td valign=\"top\">F.C. Prenger Jr., <em>Heat Pipe Computer Program (HTPIPE) User's Manual</em>, LA-8101-M, Los Alamos Scientific Laboratory, 1979 (cited by FORTRAN label, e.g. [HT-3222]).</td></tr>
<tr><td valign=\"top\">[P94]</td>
    <td valign=\"top\">G.P. Peterson, <em>An Introduction to Heat Pipes: Modeling, Testing, and Applications</em>, Wiley, New York, 1994.</td></tr>
</table>
</html>"));
    end Analytic;

    package Indicators
      "Local dimensionless numbers on the solved vapour field"
      extends Modelica.Icons.FunctionsPackage;

      function entrainmentLength
        "Characteristic length of the entrainment criterion"
        extends Modelica.Icons.Function;
        input ATHOS.Wicks.WickGeometry wick "Wick record";
        input ATHOS.OperatingLimits.EntrainmentClosure closure
          "Entrainment closure";
        output SI.Length a "Characteristic length";
      algorithm
        a := if closure == ATHOS.OperatingLimits.EntrainmentClosure.Chi then 2*
          wick.r_hs else wick.lambda_HTPIPE/(2*pi);
        annotation (Documentation(info="<html>
<p>Returns the length a of We = rho<sub>v</sub> u<sup>2</sup> a/sigma from the wick record:
a = 2 r<sub>h,s</sub> = w (<code>Chi</code>; [C72], [F], [SKT] Eq. 8) or a = lambda/(2 pi), lambda = 2 r<sub>eff</sub> + d<sub>wire</sub>
(<code>HTPIPE</code>; [HT-1110]), see <a href=\"modelica://ATHOS.OperatingLimits.EntrainmentClosure\">EntrainmentClosure</a>.
The same length is used by the analytic estimate and by the local Weber number, so both refer to the same
criterion.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
<tr><td valign=\"top\">[F]</td>
    <td valign=\"top\">A. Faghri, <em>Heat Pipe Science and Technology</em>, 2nd ed., Global Digital Press, 2016.</td></tr>
<tr><td valign=\"top\">[SKT]</td>
    <td valign=\"top\">J.E. Hansel, R.A. Berry, D. Andrs, R.C. Martineau, <em>Sockeye Theory Manual</em>, INL/EXT-19-54395, Idaho National Laboratory, 2020.</td></tr>
<tr><td valign=\"top\">[HT]</td>
    <td valign=\"top\">F.C. Prenger Jr., <em>Heat Pipe Computer Program (HTPIPE) User's Manual</em>, LA-8101-M, Los Alamos Scientific Laboratory, 1979 (cited by FORTRAN label, e.g. [HT-3222]).</td></tr>
</table>
</html>"));
      end entrainmentLength;

      function weber
        "Local Weber number of the vapour shearing the wick"
        extends Modelica.Icons.Function;
        input SI.Density rho_v "Vapour density";
        input SI.Velocity u "Vapour velocity";
        input SI.SurfaceTension sigma "Surface tension";
        input SI.Length a "Characteristic length (entrainmentLength)";
        output Real We "Weber number";
      algorithm
        We := rho_v*u^2*a/sigma;
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns We = rho<sub>v</sub> u<sup>2</sup> a/sigma, with a from <a href=\"modelica://ATHOS.OperatingLimits.Indicators.entrainmentLength\">entrainmentLength</a>. We = 1 marks the onset of entrainment.</p>
</html>"));
      end weber;

      function mach
        "Local Mach number"
        extends Modelica.Icons.Function;
        input SI.Velocity u "Vapour velocity";
        input SI.Velocity c "Sound speed";
        output Real Ma "Mach number";
      algorithm
        Ma := abs(u)/c;
        annotation (Documentation(info="<html>
<p>Returns Ma = |u|/c. The sound speed is chosen by the caller (see <a href=\"modelica://ATHOS.OperatingLimits.SoundSpeed\">SoundSpeed</a>).</p>
</html>"));
      end mach;
      annotation (Documentation(info="<html>
<p>Local Mach and Weber numbers evaluated on the vapour field solved by a component, and the characteristic
length of the entrainment criterion taken from the wick record. They are used by
<a href=\"modelica://ATHOS.OperatingLimits.LimitMonitor\">LimitMonitor</a>.</p>
</html>"));
    end Indicators;

    model LimitMonitor
      "Operating limits of one heat pipe: local indicators and analytic estimates"
      import SI = Modelica.Units.SI;

      replaceable package Medium = ATHOS.Media.Sodium               "Working fluid"
        annotation (choicesAllMatching=true);

      // --- Heat pipe, passed by the component ---
      parameter Integer n "Number of axial cells";
      parameter ATHOS.Wicks.WickGeometry wick "Wick record of the heat pipe";
      parameter SI.Area A_v "Vapour flow area";
      parameter SI.Length Lev "Evaporator length";
      parameter SI.Length Lad "Adiabatic length";
      parameter SI.Length Lcon "Condenser length";
      parameter SI.Acceleration g_x = 0 "Gravity along +x (evaporator -> condenser)";
      parameter SI.ThermalConductivity k_eff "Effective conductivity of the liquid-saturated wick (boiling limit)";

      // --- Options ---
      parameter SI.Temperature T_ref(displayUnit="K") "Temperature of the analytic estimates";
      parameter ATHOS.OperatingLimits.SoundSpeed soundSpeed=ATHOS.OperatingLimits.SoundSpeed.Saturated
        "Sound speed of the local Mach number (set by the component: Saturated for 2Eqs, Frozen for 3Eqs)"
        annotation (Evaluate=true);
      parameter ATHOS.OperatingLimits.EntrainmentClosure entrainmentClosure=ATHOS.OperatingLimits.EntrainmentClosure.Chi
        "Closure of We_max, entrainmentMargin and Q_entrainment (both closures are always reported)"
        annotation (Evaluate=true);
      parameter SI.Radius r_nucl = 2.54e-7
        "Nucleation radius of the boiling limit ([P94] value; Q_boiling scales as 1/r_nucl)";
      parameter Real AR_profile = 0
        "Velocity-profile factor of the analytic capillary limit (0 = linear form of [C]; 1.234 laminar [HT-510])";

      // --- Vapour field, bound by the component ---
      input SI.Temperature T[n] "Vapour temperature";
      input SI.Density rho[n] "Vapour density";
      input SI.Velocity u[n] "Vapour velocity";

      // --- Mechanistic indicators ---
      SI.Velocity c[n] "Sound speed (soundSpeed)";
      Real Mach[n] "Local Mach number";
      Real We_Chi[n] "Local Weber number, Chi length";
      Real We_HTPIPE[n] "Local Weber number, HTPIPE length";
      Real Mach_max = noEvent(max(Mach)) "Peak Mach number";
      Real We_max_Chi = noEvent(max(We_Chi)) "Peak Weber number, Chi length";
      Real We_max_HTPIPE = noEvent(max(We_HTPIPE)) "Peak Weber number, HTPIPE length";
      Real We_max = if entrainmentClosure ==ATHOS.OperatingLimits.EntrainmentClosure.Chi
        then We_max_Chi else We_max_HTPIPE "Peak Weber number of the selected closure";
      Real sonicMargin = 1 - Mach_max "1 - Mach_max: negative means the sonic limit is exceeded";
      Real entrainmentMargin = 1 - We_max "1 - We_max: negative means the entrainment limit is exceeded";

      // --- Analytic estimates at T_ref ---
      final parameter SI.Length L_eff = Lad + (Lev + Lcon)/2 "Effective length";
      final parameter SI.Length a_Chi = ATHOS.OperatingLimits.Indicators.entrainmentLength(
        wick,ATHOS.OperatingLimits.EntrainmentClosure.Chi)                "Entrainment length, Chi";
      final parameter SI.Length a_HTPIPE = ATHOS.OperatingLimits.Indicators.entrainmentLength(
        wick,ATHOS.OperatingLimits.EntrainmentClosure.HTPIPE)                "Entrainment length, HTPIPE";
      final parameter SI.Density rho_v_ref = Medium.VaporDensity_fun(T_ref) "Vapour density at T_ref";
      final parameter SI.Pressure p_v_ref = Medium.SaturationPressure_fun(T_ref) "Vapour pressure at T_ref";
      final parameter SI.Density rho_l_ref = Medium.LiquidDensity_fun(T_ref) "Liquid density at T_ref";
      final parameter SI.SpecificEnthalpy h_lv_ref = Medium.VaporEnthalpy_fun(T_ref) - Medium.LiquidEnthalpy_fun(T_ref)
        "Latent heat at T_ref";
      final parameter SI.SurfaceTension sigma_ref = Medium.SurfaceTension_fun(T_ref) "Surface tension at T_ref";
      final parameter SI.DynamicViscosity mu_l_ref = Medium.LiquidViscosity_fun(T_ref) "Liquid viscosity at T_ref";
      final parameter SI.DynamicViscosity mu_v_ref = Medium.VaporViscosity_fun(T_ref) "Vapour viscosity at T_ref";
      final parameter SI.Power Q_capillary = ATHOS.OperatingLimits.Analytic.capillary(
        sigma_ref, wick.r_eff, rho_l_ref, mu_l_ref, wick.AK_liquid, h_lv_ref, rho_v_ref, mu_v_ref, A_v,
        Lev, Lad, Lcon, g_x, AR_profile) "Analytic capillary limit";
      final parameter SI.Power Q_sonic = ATHOS.OperatingLimits.Analytic.sonicLevy(
        A_v, rho_v_ref, h_lv_ref, Medium.VaporSoundSpeed_fun(T_ref), 5.0/3.0) "Sonic limit, Levy";
      final parameter SI.Power Q_sonic_Busse = ATHOS.OperatingLimits.Analytic.sonicBusse(
        A_v, h_lv_ref, rho_v_ref, p_v_ref) "Sonic limit, Busse";
      final parameter SI.Power Q_entrainment_Chi = ATHOS.OperatingLimits.Analytic.entrainment(
        A_v, h_lv_ref, sigma_ref, rho_v_ref, wick,ATHOS.OperatingLimits.EntrainmentClosure.Chi)
        "Entrainment limit, Chi length";
      final parameter SI.Power Q_entrainment_HTPIPE = ATHOS.OperatingLimits.Analytic.entrainment(
        A_v, h_lv_ref, sigma_ref, rho_v_ref, wick,ATHOS.OperatingLimits.EntrainmentClosure.HTPIPE)
        "Entrainment limit, HTPIPE length";
      final parameter SI.Power Q_entrainment =
        if entrainmentClosure ==ATHOS.OperatingLimits.EntrainmentClosure.Chi
        then Q_entrainment_Chi else Q_entrainment_HTPIPE "Entrainment limit of the selected closure";
      final parameter SI.Power Q_viscous = ATHOS.OperatingLimits.Analytic.viscous(
        A_v, wick.R_i, h_lv_ref, rho_v_ref, p_v_ref, mu_v_ref, L_eff) "Viscous limit, Busse";
      final parameter SI.Power Q_boiling = ATHOS.OperatingLimits.Analytic.boiling(
        Lev, k_eff, T_ref, sigma_ref, h_lv_ref, rho_v_ref, wick.R_clad_i, wick.R_i, r_nucl, wick.r_eff)
        "Boiling limit";

    equation
      for j in 1:n loop
        c[j] = if soundSpeed == ATHOS.OperatingLimits.SoundSpeed.Saturated
           then Medium.VaporSoundSpeedSat_fun(T[j]) else
          Medium.VaporSoundSpeed_fun(T[j]);
        Mach[j] = ATHOS.OperatingLimits.Indicators.mach(u[j], c[j]);
        We_Chi[j] = ATHOS.OperatingLimits.Indicators.weber(
              rho[j],
              u[j],
              Medium.SurfaceTension_fun(T[j]),
              a_Chi);
        We_HTPIPE[j] = ATHOS.OperatingLimits.Indicators.weber(
              rho[j],
              u[j],
              Medium.SurfaceTension_fun(T[j]),
              a_HTPIPE);
      end for;

      annotation (
        Icon(graphics={
          Rectangle(extent={{-100,100},{100,-100}}, lineColor={0,0,0}, fillColor={255,255,170},
            fillPattern=FillPattern.Solid),
          Text(extent={{-90,40},{90,-40}}, textString="limits", textColor={0,0,0}),
          Text(extent={{-150,150},{150,110}}, textString="%name", textColor={0,0,255})}),
        Documentation(info="<html>
<p>Instantiated by BaseClasses.PartialHeatPipe as <code>limits</code>, with the vapour field (T, rho, u) of the
component. Mechanistic: local Mach and Weber numbers and their peaks; margins 1 - Mach_max and 1 - We_max (the
mechanistic capillary margin is <code>capillaryMargin</code> of the heat pipe). Analytic, at T_ref (default: Top of the
component): capillary, sonic (Levy [C72] and Busse [R]), entrainment (both closures), viscous and boiling limits. The
entrainment length is taken from the wick record (Wicks.WickGeometry.r_hs, lambda_HTPIPE), so the analytic estimate and
We = 1 on the solved field use the same criterion. The viscous and boiling limits are only analytic: neither vapour
core resolves nucleation in the wick, and the viscous limit (vapour pressure falling to zero at the condenser end, at
low temperature) is not flagged by an indicator.</p>
<p>Geometry of the analytic estimates: the reference section of the heat pipe, i.e. the scalar diameters
(<code>A_v</code> = Av) and the reference wick record. With a non-uniform section (per-cell diameters of
PartialGeometry) they refer to that section, not to the narrowest one or to the local wick: with a throat narrower than
the reference core they overestimate the limits. Mach and Weber are local (per-cell vapour field) and stay valid.</p>
<h4>Outputs</h4>
<ul>
<li>Mechanistic: <code>Mach[n]</code>, <code>We_Chi[n]</code>, <code>We_HTPIPE[n]</code>, their peaks,
<code>sonicMargin</code> = 1 - Mach<sub>max</sub>, <code>entrainmentMargin</code> = 1 - We<sub>max</sub> (negative: limit
exceeded).</li>
<li>Analytic at <code>T_ref</code>: <code>Q_capillary</code>, <code>Q_sonic</code> (Levy), <code>Q_sonic_Busse</code>,
<code>Q_entrainment_Chi</code>, <code>Q_entrainment_HTPIPE</code>, <code>Q_entrainment</code> (selected closure),
<code>Q_viscous</code>, <code>Q_boiling</code>.</li>
</ul>
<p>The nucleation radius of the boiling limit, <code>r_nucl</code> = 0.254 &mu;m, is the value of [P94]; Q<sub>boiling</sub>
scales as 1/r<sub>nucl</sub> and the literature values disagree.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[C]</td>
    <td valign=\"top\">S.W. Chi, <em>Heat Pipe Theory and Practice: A Sourcebook</em>, Hemisphere, Washington, 1976.</td></tr>
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
<tr><td valign=\"top\">[R]</td>
    <td valign=\"top\">D.A. Reay, P.A. Kew, R.J. McGlen, <em>Heat Pipes: Theory, Design and Applications</em>, 6th ed., Butterworth-Heinemann, Oxford, 2014.</td></tr>
<tr><td valign=\"top\">[HT]</td>
    <td valign=\"top\">F.C. Prenger Jr., <em>Heat Pipe Computer Program (HTPIPE) User's Manual</em>, LA-8101-M, Los Alamos Scientific Laboratory, 1979 (cited by FORTRAN label, e.g. [HT-3222]).</td></tr>
<tr><td valign=\"top\">[P94]</td>
    <td valign=\"top\">G.P. Peterson, <em>An Introduction to Heat Pipes: Modeling, Testing, and Applications</em>, Wiley, New York, 1994.</td></tr>
</table>
</html>"));
    end LimitMonitor;

    annotation (Documentation(info="<html>
<p>Operating limits of the heat pipe, in three parts.</p>
<ul>
<li><a href=\"modelica://ATHOS.OperatingLimits.Analytic\">Analytic</a>: closed-form steady estimates of every limit
(capillary, sonic, entrainment, viscous, boiling), to be used where a component cannot resolve a limit
mechanistically, or as overlays on a simulation;</li>
<li><a href=\"modelica://ATHOS.OperatingLimits.Indicators\">Indicators</a>: local Mach and Weber numbers on the solved
vapour field (T, rho, u), with the characteristic length of the entrainment criterion taken from the wick record;</li>
<li><a href=\"modelica://ATHOS.OperatingLimits.LimitMonitor\">LimitMonitor</a>: the model instantiated by
Components.BaseClasses.PartialHeatPipe (component <code>limits</code>), which evaluates the indicators along the pipe
and the analytic estimates at a reference temperature.</li>
</ul>
<p>The 2-equation and 3-equation heat pipes resolve the capillary limit (<code>capillaryMargin</code> of
PartialHeatPipe), the sonic limit (Mach number on the solved field) and the entrainment limit (Weber number on the solved
field) mechanistically. The mechanistic capillary limit is not in this package: it is part of the physics of
PartialHeatPipe (liquid pressure distribution, wet point, dry-out feedback), which calls the functions of
<a href=\"modelica://ATHOS.Wicks\">Wicks</a>. The viscous and boiling limits are only analytic.</p>
<p>Stopping a simulation when a limit is reached is left to the model that uses the heat pipe, never to a component.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
<tr><td valign=\"top\">[F]</td>
    <td valign=\"top\">A. Faghri, <em>Heat Pipe Science and Technology</em>, 2nd ed., Global Digital Press, 2016.</td></tr>
<tr><td valign=\"top\">[HT]</td>
    <td valign=\"top\">F.C. Prenger Jr., <em>Heat Pipe Computer Program (HTPIPE) User's Manual</em>, LA-8101-M, Los Alamos Scientific Laboratory, 1979 (cited by FORTRAN label, e.g. [HT-3222]).</td></tr>
<tr><td valign=\"top\">[SKT]</td>
    <td valign=\"top\">J.E. Hansel, R.A. Berry, D. Andrs, R.C. Martineau, <em>Sockeye Theory Manual</em>, INL/EXT-19-54395, Idaho National Laboratory, 2020.</td></tr>
</table>
</html>"));
  end OperatingLimits;

  // --- Components ---
  package Components
    "Heat-pipe components, from the lowest to the highest fidelity"
    extends Modelica.Icons.Package;

    package BaseClasses
      "Geometry and common part of the heat-pipe components"
      extends Modelica.Icons.BasesPackage;

      partial model PartialGeometry
        "Geometry and axial finite-volume mesh of a heat pipe"
        import SI = Modelica.Units.SI;
        constant Real pi = Modelica.Constants.pi;

        // Heat-pipe geometry -> user-provided parameters
        parameter SI.Diameter Dwick_i = 0.01231 "Inner diameter of wick"
          annotation (Dialog(group="Geometry"));
        parameter SI.Diameter Dwick_o = 0.01300 "Outer diameter of wick"
          annotation (Dialog(group="Geometry"));
        parameter SI.Diameter Dclad_i = 0.01410 "Inner diameter of cladding"
          annotation (Dialog(group="Geometry"));
        parameter SI.Diameter Dclad_o = Dclad_i "Outer diameter of cladding (default: zero-thickness cladding; set > Dclad_i and nR_clad > 0 to model the cladding layer)"
          annotation (Dialog(group="Geometry"));
        parameter SI.Length Lev = 0.30 "Evaporator length"
          annotation (Dialog(group="Geometry"));
        parameter SI.Length Lad = 0.20 "Adiabatic length (0 with n_ad = 0: no adiabatic section)"
          annotation (Dialog(group="Geometry"));
        parameter SI.Length Lcon = 0.30 "Condenser length"
          annotation (Dialog(group="Geometry"));

        // Axial mesh
        parameter Integer n_ev(min=1) = 10 "Number of evaporator axial cells"
          annotation (Dialog(group="Mesh: axial cells"));
        parameter Integer n_ad(min=0) = 10 "Number of adiabatic axial cells (0: no adiabatic section, with Lad = 0)"
          annotation (Dialog(group="Mesh: axial cells"));
        parameter Integer n_con(min=1) = 10 "Number of condenser axial cells"
          annotation (Dialog(group="Mesh: axial cells"));

        // Useful geometrical variables derived from the heat-pipe geometry
        final parameter SI.Radius Rclad_i = Dclad_i/2 "Inner radius of cladding";
        final parameter SI.Radius Rclad_o = Dclad_o/2 "Outer radius of cladding";
        final parameter SI.Radius Rwick_i = Dwick_i/2 "Inner radius of wick";
        final parameter SI.Radius Rwick_o = Dwick_o/2 "Outer radius of wick";
        final parameter SI.Area Ahp = pi*(Rclad_i^2) "Cross-sectional area of heat pipe";
        final parameter SI.Area Acore = pi*(Rwick_i^2) "CS area of core region";
        final parameter SI.Area Awick = pi*((Rwick_o^2) - (Rwick_i^2)) "CS area of wick region";
        final parameter SI.Area Aann = Ahp - Acore - Awick "CS area of annulus region";
        final parameter SI.Area A_wickRegion = Aann + Awick
          "Total cross-section of the liquid-bearing region (wick matrix + annulus, solid included).
     This is the volume over which the interfacial advection source is spread, NOT a flow area:
     the flow area is wick.A_liquid.";
        final parameter SI.Length Lhp = Lev + Lad + Lcon "Total length of heat pipe";
        final parameter SI.Area Av = Acore "Vapor flow area";

        // --- Spatial domain ---
        final parameter Integer n = n_ev + n_ad + n_con "Number of total axial cells";
        // Evaporator
        final parameter SI.Length x0_ev = 0;
        final parameter SI.Length xn_ev = Lev;
        final parameter SI.Length dx_ev = (xn_ev - x0_ev)/n_ev;
        final parameter SI.Length x_interface_ev[n_ev + 1] = linspace(x0_ev, xn_ev, n_ev + 1);
        final parameter SI.Length x_ev[n_ev] = {x_interface_ev[i] + dx_ev/2 for i in 1:n_ev};
        // Adiabatic
        final parameter SI.Length x0_ad = Lev;
        final parameter SI.Length xn_ad = Lev + Lad;
        final parameter SI.Length dx_ad = if n_ad > 0 then (xn_ad - x0_ad)/n_ad else 0 "0 without adiabatic section";
        // Written out instead of linspace, which needs at least 2 points (n_ad = 0 leaves the single face x = Lev)
        final parameter SI.Length x_interface_ad[n_ad + 1] = {x0_ad + (i - 1)*dx_ad for i in 1:n_ad + 1};
        final parameter SI.Length x_ad[n_ad] = {x_interface_ad[i] + dx_ad/2 for i in 1:n_ad};
        // Condenser
        final parameter SI.Length x0_con = Lev + Lad;
        final parameter SI.Length xn_con = Lhp;
        final parameter SI.Length dx_con = (xn_con - x0_con)/n_con;
        final parameter SI.Length x_interface_con[n_con + 1] = linspace(x0_con, xn_con, n_con + 1);
        final parameter SI.Length x_con[n_con] = {x_interface_con[i] + dx_con/2 for i in 1:n_con};
        // Cell centres and widths
        final parameter SI.Length x[n] = {if i <= n_ev then x_ev[i]
                                          elseif i <= n_ev + n_ad then x_ad[i - n_ev]
                                          else x_con[i - n_ev - n_ad] for i in 1:n};
        final parameter SI.Length dx[n] = {if i <= n_ev then dx_ev
                                           elseif i <= n_ev + n_ad then dx_ad
                                           else dx_con for i in 1:n};
        // Distance between adjacent cell centres (index j = axial face j, between cells j-1 and j)
        final parameter SI.Length dist_x[n + 1] = cat(1, {dx[1]/2}, {(dx[j - 1] + dx[j])/2 for j in 2:n}, {dx[n]/2});

        // --- Per-cell cross-section. Default: uniform, equal to the scalar diameters above, which also define
        // the reference wick record. HeatPipe2Eqs and HeatPipe3Eqs accept a non-uniform section (quasi-1D vapour core);
        // the resistance-network and conduction heat pipes assert a uniform one. ---
        parameter SI.Diameter Dwick_i_x[n] = fill(Dwick_i, n) "Per-cell inner wick diameter (= vapour-core diameter)"
          annotation (Dialog(group="Geometry (per cell)"));
        parameter SI.Diameter Dwick_o_x[n] = fill(Dwick_o, n) "Per-cell outer wick diameter"
          annotation (Dialog(group="Geometry (per cell)"));
        parameter SI.Diameter Dclad_i_x[n] = fill(Dclad_i, n) "Per-cell inner cladding diameter"
          annotation (Dialog(group="Geometry (per cell)"));
        parameter SI.Diameter Dclad_o_x[n] = fill(Dclad_o, n) "Per-cell outer cladding diameter"
          annotation (Dialog(group="Geometry (per cell)"));
        final parameter Boolean uniformSection =
          sum(abs(Dwick_i_x[j] - Dwick_i) + abs(Dwick_o_x[j] - Dwick_o) + abs(Dclad_i_x[j] - Dclad_i) + abs(Dclad_o_x[j] - Dclad_o)
              for j in 1:n) <= 0 "true if every per-cell diameter equals the scalar one";
        final parameter SI.Radius Rwick_i_x[n] = {Dwick_i_x[j]/2 for j in 1:n};
        final parameter SI.Radius Rwick_o_x[n] = {Dwick_o_x[j]/2 for j in 1:n};
        final parameter SI.Radius Rclad_i_x[n] = {Dclad_i_x[j]/2 for j in 1:n};
        final parameter SI.Radius Rclad_o_x[n] = {Dclad_o_x[j]/2 for j in 1:n} "Per-cell outer radius (external BCs)";
        final parameter SI.Area Av_x[n] = {pi*(Rwick_i_x[j]^2) for j in 1:n} "Per-cell vapour flow area";
        final parameter SI.Area A_wickRegion_x[n] = {(pi*(Rclad_i_x[j]^2) - pi*(Rwick_i_x[j]^2) - pi*((Rwick_o_x[j]^2) - (Rwick_i_x[j]^2)))
                                                     + pi*((Rwick_o_x[j]^2) - (Rwick_i_x[j]^2)) for j in 1:n}
          "Per-cell liquid-bearing cross-section (wick + annulus), as A_wickRegion";
        parameter Boolean faceAreaMean = false
          "Interior face area of the vapour core: false = min of the two cells (RECOMMENDED for steps and tapers: the flow
     passes the smaller section, the rest is a step wall); true = arithmetic mean (more uniform mass flow on a smooth
     taper, but an odd-even pressure oscillation at the narrowest cells: 270 Pa between the two throat cells of a
     10-cell nozzle, 60 Pa with 20 cells)"
          annotation (Evaluate=true, Dialog(group="Geometry (per cell)"));
        // Interior face f (between cells f-1 and f): open area A_face; the rest of each cell's end area is a step wall
        // (negative for the smaller cell when faceAreaMean: the p dA/dx bookkeeping is the same). aL/aR = face area over
        // the area of the cell on the left/right (1 for a uniform section and at the caps).
        final parameter SI.Area A_face[n + 1] = cat(1, {Av_x[1]},
          {if faceAreaMean then 0.5*(Av_x[f - 1] + Av_x[f]) else min(Av_x[f - 1], Av_x[f]) for f in 2:n}, {Av_x[n]})
          "Vapour-core face area";
        final parameter Real aL[n + 1] = cat(1, {1.0}, {A_face[f]/Av_x[f - 1] for f in 2:n}, {1.0})
          "Face open area / area of the cell on its left";
        final parameter Real aR[n + 1] = cat(1, {1.0}, {A_face[f]/Av_x[f] for f in 2:n}, {1.0})
          "Face open area / area of the cell on its right";

      equation
        assert(if n_ad > 0 then Lad > 0 else Lad <= 0,
          "PartialGeometry: n_ad = 0 (no adiabatic section) requires Lad = 0, and n_ad > 0 requires Lad > 0");

        annotation (Documentation(info="<html>
<p>Geometry of the heat pipe and its axial finite-volume mesh. There is ONE definition, inherited by every part
and by the assembled heat pipes, which pass their values down with <code>final</code> modifiers.</p>
<h4>Geometry</h4>
<p>Diameters of the wick (<code>Dwick_i</code> = vapour core, <code>Dwick_o</code>) and of the cladding
(<code>Dclad_i</code>, <code>Dclad_o</code>; by default a zero-thickness cladding, <code>Dclad_o = Dclad_i</code>);
lengths of evaporator, adiabatic section and condenser (<code>Lev</code>, <code>Lad</code>, <code>Lcon</code>,
<code>Lhp</code> = their sum). Derived radii and cross-sections: <code>Av</code> (vapour flow area),
<code>A_wickRegion</code> (wick + annulus, the volume over which the interfacial advection source is spread; it is not
a flow area: the flow area is <code>wick.A_liquid</code>).</p>
<h4>Axial mesh</h4>
<p>Cell-centred finite volumes, uniform in each section: <code>n_ev</code>, <code>n_ad</code>, <code>n_con</code> cells
(<code>n</code> in total) with centres <code>x[n]</code> measured from the evaporator end cap, widths <code>dx[n]</code>
and centre-to-centre distances <code>dist_x[n+1]</code> (face j lies between cells j-1 and j; the end faces are the
caps). A heat pipe without adiabatic section has <code>n_ad = 0</code> and <code>Lad = 0</code> (asserted): the
condenser starts at the face x = Lev and <code>AdiabaticPort</code> has size 0.</p>
<h4>Per-cell cross-section</h4>
<p>The per-cell diameters <code>Dwick_i_x</code>, <code>Dwick_o_x</code>, <code>Dclad_i_x</code>, <code>Dclad_o_x</code>
default to the scalar ones (<code>uniformSection = true</code>). HeatPipe2Eqs and HeatPipe3Eqs accept a non-uniform
section (quasi-1D vapour core); the resistance-network and conduction-based heat pipes assert a uniform one. An interior
face of the vapour core has the open area <code>A_face</code> (minimum of the two cells, or their mean with
<code>faceAreaMean = true</code>); the rest of each cell end is a step wall, and <code>aL</code>, <code>aR</code> are
the face area over the area of the cell on its left/right (1 for a uniform section).</p>
</html>"));
      end PartialGeometry;

      partial model PartialHeatPipe
        "Common part of the LCVF heat pipes (wall, wick, ports, capillary limit)"
        extends ATHOS.Components.BaseClasses.PartialGeometry;

        import SI = Modelica.Units.SI;
        import Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_a;
        import Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_b;

        replaceable package Medium = ATHOS.Media.Sodium               "Working fluid"
          annotation (choicesAllMatching=true);

        // Number of heat pipes
        parameter Integer n_HP = 1 "Number of parallel heat pipes";
        parameter SI.Temperature Top(displayUnit="K") = 800 "Guess operating temperature";
        parameter SI.Acceleration g_x = 0 "Gravitational acceleration in axial direction";

        // ------------------------------------------------------------------
        // --- WICK STRUCTURE -----------------------------------------------
        // ------------------------------------------------------------------
        // SINGLE description of the capillary structure, passed unchanged to the parts:
        //   wick.porosity     -> effective k and rho*c of the wick layer (wall, 2D conduction)
        //   wick.A_int_prime  -> interfacial area per unit length (vapour core: mass, momentum and
        //                        energy sources; wall: interface boundary condition)
        //   wick.A_liquid     -> liquid flow area (liquid velocity, evaporator inventory)
        //   wick.AK_liquid    -> liquid hydraulic conductance sum(A_i*K_i) (liquid pressure drop)
        //   wick.r_eff        -> capillary head 2*sigma/r_eff
        parameter ATHOS.Wicks.WickGeometry wick(
          wickType=ATHOS.Wicks.WickType.Annular,
          R_i=Rwick_i,
          R_wick_o=Rwick_o,
          R_clad_i=Rclad_i,
          porosity_screen=0.70,
          K_screen=1e-10,
          poreRadiusDefinition=ATHOS.Wicks.PoreRadiusDefinition.UserDefined,
          r_eff_user=20e-6) "Capillary structure"
          annotation (choicesAllMatching=true, Dialog(group="Wick"));
        final parameter ATHOS.Wicks.WickGeometry wick_x[n](
          each wickType=wick.wickType,
          each t_screen=wick.t_screen,
          each meshNumber=wick.meshNumber,
          each porosity_screen=wick.porosity_screen,
          each phi_screen=wick.phi_screen,
          each poreRadiusDefinition=wick.poreRadiusDefinition,
          each r_eff_user=wick.r_eff_user,
          each K_screen=wick.K_screen,
          each d_wire=wick.d_wire,
          each N_g=wick.N_g,
          each t_land=wick.t_land,
          each D_groove=wick.D_groove,
          each grooveFriction=wick.grooveFriction,
          each groovePitchRadius=wick.groovePitchRadius,
          R_i=Rwick_i_x,
          R_wick_o=Rwick_o_x,
          R_clad_i=Rclad_i_x)
          "Per-cell copy of the wick record (local radii): A_liquid and AK_liquid per cell for the inventory and the capillary limit";
        final parameter SI.Area A_liquid_x[n] = {wick_x[j].A_liquid for j in 1:n} "Per-cell liquid flow area";
        final parameter SI.Volume V_core_con = sum(if j > n_ev + n_ad then Av_x[j]*dx[j] else 0 for j in 1:n) "Vapour-core volume of the condenser";
        final parameter Real AK_liquid_x[n](each unit="m4") = {wick_x[j].AK_liquid for j in 1:n} "Per-cell liquid hydraulic conductance";

        parameter ATHOS.Wicks.ConductivityModel conductivityModel=ATHOS.Wicks.ConductivityModel.Parallel
          "Closure for the effective conductivity of the capillary layer.
     Parallel = eps*k_l + (1-eps)*k_w ([C72] Eq.(2.25), [H] Eq. 9). Screen = wrapped-screen
     model, [C72] Eq.(2.26)." annotation (Dialog(group="Wick"));

        // ----------------------------
        // --- 2D LIQUID CONDUCTION ---
        // ----------------------------
        parameter Integer nR_wick = 2 "Radial cells in the wick (Rwick_i .. Rwick_o)"
          annotation (Dialog(group="Mesh: radial cells"));
        parameter Integer nR_gap = 2 "Radial cells in the liquid annulus (Rwick_o .. Rclad_i); set 0 if no gap"
          annotation (Dialog(group="Mesh: radial cells"));
        parameter Integer nR_clad = 0 "Radial cells in the cladding (Rclad_i .. Rclad_o); set 0 if Dclad_o = Dclad_i"
          annotation (Dialog(group="Mesh: radial cells"));
        final parameter Integer nR = nR_wick + nR_gap + nR_clad "Total number of radial cells";

        parameter SI.ThermalConductivity kclad = 100 annotation (Dialog(group="Solid materials"));
        parameter SI.SpecificHeatCapacity cclad = 500 annotation (Dialog(group="Solid materials"));
        parameter SI.Density rhoclad = 1000 annotation (Dialog(group="Solid materials"));
        parameter SI.ThermalConductivity kwick = 100 annotation (Dialog(group="Solid materials"));
        parameter SI.SpecificHeatCapacity cwick = 500 annotation (Dialog(group="Solid materials"));
        parameter SI.Density rhowick = 1000 annotation (Dialog(group="Solid materials"));
        parameter Boolean useCladMaterial = false
          "true: cladding k, cp, rho from CladMaterial at the local temperature; false: constants kclad, cclad, rhoclad"
          annotation (Evaluate=true, Dialog(group="Solid materials"));
        replaceable package CladMaterial = ATHOS.Media.Solids.TZM
          constrainedby ATHOS.Media.Solids.PartialSolidMaterial
          "Cladding material (used if useCladMaterial)"
          annotation (choicesAllMatching=true, Dialog(group="Solid materials", enable=useCladMaterial));
        parameter Boolean useWickMaterial = false
          "true: k, cp, rho of the wick solid (wires) from WickMaterial at the local temperature; false: constants kwick, cwick, rhowick"
          annotation (Evaluate=true, Dialog(group="Solid materials"));
        replaceable package WickMaterial = ATHOS.Media.Solids.TZM
          constrainedby ATHOS.Media.Solids.PartialSolidMaterial
          "Material of the wick solid (used if useWickMaterial)"
          annotation (choicesAllMatching=true, Dialog(group="Solid materials", enable=useWickMaterial));

        parameter Real eps_Edot(unit="W") = 1e-3 "Regularization of the advection normalization"
          annotation (Dialog(tab="Advanced", group="Wick energy distribution"));

        // ------------------------------------------------------------------
        // --- Capillary limit ([H] Sec. 2.6, Eqs. 28-35) ------
        // ------------------------------------------------------------------
        parameter Boolean capillaryFeedback = false
          "false: the capillary limit is computed but PURELY DIAGNOSTIC. true: dry-out of the
     evaporator feeds back on the interfacial transfer. Keep it false for verification runs."
          annotation (Dialog(tab="Capillary limit"));
        parameter SI.Time tau_refill = 1 "Time constant with which the evaporator wick refills"
          annotation (Dialog(tab="Capillary limit"));
        parameter Real dryoutFrac = 0.02 "Fraction of the full inventory over which transfer fades out"
          annotation (Dialog(tab="Capillary limit"));
        parameter SI.Pressure dp_hyst = 10
          "Width of the C1 transition between depletion (margin <= -dp_hyst) and refill (margin >= dp_hyst); both fade to 0 at margin = 0"
          annotation (Dialog(tab="Capillary limit"));

        // ------------------------------------------------------------------
        // --- Inactive length: condenser pool ([H] Sec. 2.7) --
        // ------------------------------------------------------------------
        parameter Boolean poolModel = false
          "true: the working fluid in excess of the wick + annulus inventory forms a pool at the condenser end, filling the
     core cross-section ([H] Sec. 2.7); the vapour core is closed by a wall at x = Lhp - L_inactive.
     Moving-wall cores only (HeatPipe2Eqs, HeatPipe3Eqs with startup = true)"
          annotation (Evaluate=true, choices(checkBox=true), Dialog(tab="Inactive length"));
        parameter SI.Mass m_fluid = 0 "Total working-fluid mass (used by poolModel; M_excess is computed anyway)"
          annotation (Dialog(tab="Inactive length"));
        parameter SI.Length L_ncg = 0
          "Additional FIXED inactive length at the condenser end (e.g. a non-condensable gas plug), added to L_pool.
     Moving-wall cores only (startup = true)"
          annotation (Dialog(tab="Inactive length"));

        // --- Type of simulation ---
        parameter Boolean steadyState_init = true
          "true: start from the steady state (der = 0 at t = 0); T_start is then only the initial guess of the wall.
     false: uniform start at T_start (wall; vapour saturated and at rest). With a PRESCRIBED FLUX at both ends the
     steady problem is under-determined (a uniform temperature shift is a null direction): use it only when a
     boundary condition fixes the level (a radiating or convective condenser, a fixed temperature)"
          annotation (Evaluate=true, Dialog(group="Initialization"));
        parameter SI.Temperature T_start(displayUnit="K") = Top
          "Initial temperature of wall and vapour, uniform, when steadyState_init = false (initial guess of the wall
     otherwise). Top remains the scale for start/nominal attributes. With startup = true the vapour starts at
     max(T_start, T_floor), the lowest temperature its equation of state can represent"
          annotation (Dialog(group="Initialization"));

        // ------------------------------------------------------------------
        // --- Parts ----------------------------------------------------------
        // ------------------------------------------------------------------
        ATHOS.Components.Parts.WickConduction2D wall(
          redeclare final package Medium = Medium,
          final Dwick_i=Dwick_i,
          final Dwick_o=Dwick_o,
          final Dclad_i=Dclad_i,
          final Dclad_o=Dclad_o,
          final Dwick_i_x=Dwick_i_x,
          final Dwick_o_x=Dwick_o_x,
          final Dclad_i_x=Dclad_i_x,
          final Dclad_o_x=Dclad_o_x,
          final Lev=Lev,
          final Lad=Lad,
          final Lcon=Lcon,
          final n_ev=n_ev,
          final n_ad=n_ad,
          final n_con=n_con,
          final n_HP=n_HP,
          final Top=Top,
          final wick=wick,
          final conductivityModel=conductivityModel,
          final nR_wick=nR_wick,
          final nR_gap=nR_gap,
          final nR_clad=nR_clad,
          final kclad=kclad,
          final cclad=cclad,
          final rhoclad=rhoclad,
          final kwick=kwick,
          final cwick=cwick,
          final rhowick=rhowick,
          final useCladMaterial=useCladMaterial,
          redeclare final package CladMaterial = CladMaterial,
          final useWickMaterial=useWickMaterial,
          redeclare final package WickMaterial = WickMaterial,
          final eps_Edot=eps_Edot,
          final T_start=T_start,
          final SteadyState_init=steadyState_init)
          "2D conduction in wick, liquid annulus and cladding"
          annotation (Placement(transformation(extent={{-60,-80},{60,-30}})));

        // --- BCs and heat flux ---
        HeatPort_a EvaporatorPort[n_ev] "Distributed thermal port along the evaporator" annotation (Placement(transformation(extent={{-182,84},
                  {-166,100}}), iconTransformation(extent={{-182,84},{-166,100}})));
        HeatPort_b CondenserPort[n_con] "Distributed thermal port along the condenser" annotation (Placement(transformation(extent={{166,-98},
                  {182,-82}}), iconTransformation(extent={{166,-98},{182,-82}})));
        HeatPort_a AdiabaticPort[n_ad]
          "Distributed thermal port along the adiabatic section. UNCONNECTED IS ADIABATIC: an
     unconnected connector has Q_flow = 0, hence Q_ext = 0. Connect it to a hollow cylinder whose
     OUTER surface is left unconnected to carry the thermal mass of a thicker wall section
     while still losing nothing, or to a radiative link for a run that is not insulated"
          annotation (Placement(transformation(extent={{-8,84},{8,100}}),
            iconTransformation(extent={{-8,84},{8,100}})));

        // --- Radial mesh of the conduction part (post-processing) ---
        final parameter SI.Radius r_interface[nR + 1] = wall.r_interface "Radial cell faces";
        final parameter SI.Radius dr_r[nR] = wall.dr_r "Radial cell widths";
        final parameter SI.Radius r[nR] = wall.r "Radial cell centers";

        // --- Aliases of the conduction part (names kept for existing scripts) ---
        SI.Temperature T2D[nR, n] = wall.T2D "2D liquid/wick/cladding temperature";
        SI.ThermalConductivity k2D[nR, n] = wall.k2D "Cell thermal conductivity";
        SI.ThermalConductivity k_r_face[nR + 1, n] = wall.k_r_face "Radial face conductivity";
        Real Q_ext[n](each unit="W/m") = wall.Q_ext "External linear heat rate (per heat pipe)";
        SI.Temperature T_o[n] = wall.T_o "Outer surface temperature (= temperature of the external ports)";
        SI.Temperature l_T[n] = wall.T_surf
          "Liquid temperature at the wick inner surface";
        Real Q_flow_in(unit="W") = wall.Q_flow_in
          "Heat through the evaporator ports, all n_HP pipes (sum of EvaporatorPort.Q_flow: positive into the heat pipe)";
        Real Q_flow_out(unit="W") = wall.Q_flow_out
          "Heat through the condenser ports, all n_HP pipes (sum of CondenserPort.Q_flow: negative when heat is rejected)";

        // --- Vapour-side quantities used by the capillary limit: DEFINED BY THE EXTENDING MODEL ---
        final parameter SI.Pressure p_nom = Medium.SaturationPressure_fun(Top) "Pressure scale";
        SI.Pressure p[n](each start=p_nom, each nominal=p_nom, each displayUnit="Pa") "Vapor pressure (from the vapour core)";
        Real Gamma_int[n](each unit="kg/(m2.s)", each nominal=1e-2) "Interfacial mass flux liquid -> vapor (from the vapour core)";
        SI.Temperature T[n](each start=Top, each nominal=Top, each displayUnit="K") "Vapor temperature (from the vapour core)";
        SI.Density rho[n] "Vapor density (from the vapour core)";
        SI.Velocity u[n] "Vapor velocity (from the vapour core)";

        // --- Operating limits: indicators on the vapour field and analytic estimates ---
        ATHOS.OperatingLimits.LimitMonitor limits(
          redeclare final package Medium = Medium,
          final n=n,
          final wick=wick,
          final A_v=Av,
          final Lev=Lev,
          final Lad=Lad,
          final Lcon=Lcon,
          final g_x=g_x,
          final k_eff=ATHOS.Wicks.wickConductivity(
                    wick,
                    Medium.LiquidThermalConductivity_fun(Top),
                    if useWickMaterial then WickMaterial.thermalConductivity(
                Top) else kwick,
                    conductivityModel),
          T_ref=Top,
          T=T,
          rho=rho,
          u=u)
          "Operating limits (Mach, Weber, analytic estimates); the capillary margin is capillaryMargin"
          annotation (Placement(transformation(extent={{100,40},{140,80}})));

        // --- Capillary limit ---
        SI.Power Qdot[n] "Axial heat rate carried by the vapour";
        SI.Temperature T_liq_ref(start=Top, nominal=Top) "Representative liquid temperature";
        SI.Pressure p_l[n](each start=p_nom, each nominal=p_nom) "Liquid pressure distribution";
        Real dpdz_l[n](each unit="Pa/m") "Liquid pressure gradient dp_l/dx (name kept for existing scripts; z = x)";
        SI.Velocity u_l[n] "Liquid velocity";
        SI.Pressure dp_cap_max(nominal=1e3) "Available capillary pressure, 2*sigma/r_eff";
        SI.Pressure dp_demand(nominal=1e3) "Capillary demand, max(p_v - p_l)";
        Integer jWet "Index of the wet point";
        SI.Length x_wet "Axial position of the wet point";
        Real capillaryMargin "dp_cap_max - dp_demand: negative means the capillary limit is exceeded";

        // Split of the demand between the two phases.
        SI.Pressure dp_vapour = p[1] - p_anchor
          "Vapour pressure drop from the evaporator end cap to the wet-point anchor (the condenser end cap without pool
     and walls): friction plus the net inertial drop that survives the condenser recovery";
        SI.Pressure dp_liquid = dp_demand - dp_vapour
          "Liquid share of the demand (dp_demand = dp_vapour + dp_liquid when the wet point is at
     the condenser end cap)";

        SI.Mass M_ev(start=M_ev_max, fixed=true, nominal=M_ev_max) "Liquid inventory in the evaporator";

        // --- Inactive length / wet point ---
        SI.Mass M_liq_wick
          "Liquid that fills wick + annulus at the local wick-surface temperature (evaporator scaled by M_ev/M_ev_max)";
        SI.Mass M_excess "m_fluid - M_liq_wick: working fluid available for the pool (vapour inventory neglected)";
        SI.Length L_pool "Pool length (excess liquid filling the core cross-section; 0 if poolModel = false)";
        SI.Length L_inactive "Inactive condenser length, L_pool + L_ncg";
        SI.Length L_open
          "Length of the contiguous continuum (open) vapour region from the evaporator end cap: DEFINED BY THE EXTENDING
     MODEL (Lhp for cores without moving walls)";
        SI.Length x_anchor "Wet point imposed on the liquid pressure: min(L_open, Lhp - L_inactive)";
        Real jAnchor "Cell of the nearer wet-point anchor (diagnostic; the liquid pressure is interpolated at x_anchor)";
        SI.Pressure p_anchor "Vapour pressure interpolated at the wet-point anchor";
        Real f_dry "Dry-out multiplier on the interfacial transfer (1 = wet, 0 = dry)";
        final parameter SI.Mass M_ev_max = (if uniformSection then wick.A_liquid*Lev else sum(A_liquid_x[j]*dx[j] for j in 1:n_ev))*Medium.LiquidDensity_fun(Top)
          "Liquid mass that exactly fills the evaporator section of the wick";

      equation

        // ------------------------------------------------------------------
        // --- Consistency checks of the wick record ------------------------
        // ------------------------------------------------------------------
        assert(abs(wick.R_i - Rwick_i) <= 1e-9*Rwick_i,
          "HeatPipe: wick.R_i does not match Rwick_i = Dwick_i/2. The wick record must describe the
     SAME heat pipe as the component geometry; do not override R_i, R_wick_o or R_clad_i.");
        assert(abs(wick.R_wick_o - Rwick_o) <= 1e-9*Rwick_o,
          "HeatPipe: wick.R_wick_o does not match Rwick_o = Dwick_o/2 (see wick.R_i).");
        assert(abs(wick.R_clad_i - Rclad_i) <= 1e-9*Rclad_i,
          "HeatPipe: wick.R_clad_i does not match Rclad_i = Dclad_i/2 (see wick.R_i).");

        assert(wick.r_eff > 0,
          "HeatPipe: wick.r_eff = 0. The capillary head 2*sigma/r_eff is then infinite and the
     capillary limit can NEVER be reached - a failure that looks exactly like success.");
        assert(wick.AK_liquid > 0,
          "HeatPipe: wick.AK_liquid = 0. There is no liquid return path.");
        assert(wick.A_liquid > 0, "HeatPipe: wick.A_liquid = 0, no liquid flow area.");
        assert(wick.A_int_prime > 0,
          "HeatPipe: wick.A_int_prime = 0. phi_screen is the OPEN-AREA fraction of the wick surface
     seen by the vapour; it multiplies the interfacial mass source directly.");

        assert((wick.wickType <> ATHOS.Wicks.WickType.ScreenCoveredGrooves and
          wick.wickType <> ATHOS.Wicks.WickType.OpenGrooves) or
          wick.N_g >= 1,
          "HeatPipe: wickType = ScreenCoveredGrooves or OpenGrooves requires N_g >= 1.");
        assert((wick.wickType <> ATHOS.Wicks.WickType.ScreenCoveredGrooves and
          wick.wickType <> ATHOS.Wicks.WickType.OpenGrooves) or
          wick.t_screen + wick.D_groove <= (Rwick_o - Rwick_i)*(1 + 1e-9),
          "HeatPipe: the grooved wick does not fit. t_screen + D_groove exceeds Rwick_o - Rwick_i.");
        assert(wick.wickType <> ATHOS.Wicks.WickType.OpenGrooves or
          wick.grooveFriction <> ATHOS.Wicks.GrooveFrictionModel.ClosedDuct,
          "HeatPipe: grooveFriction = ClosedDuct treats the screen as the fourth wall of the groove; an open groove has
     no screen. Use OpenGroove ([C72] Eq. 2.22, default) or Faghri.");
        assert(wick.wickType <> ATHOS.Wicks.WickType.OpenGrooves or
          conductivityModel == ATHOS.Wicks.ConductivityModel.Parallel,
          "HeatPipe: OpenGrooves needs conductivityModel = Parallel ([C72]: Eq. 2.25 for groove wicks); the Screen
     closure uses the porosity of a screen, which an open-groove wick does not have.");
        // W_groove, NOT t_land: t_land is an INPUT and is positive by construction. What has to be
        // checked is the DERIVED width, because W_groove = pitch - t_land goes negative as soon as
        // N_g*t_land exceeds the circumference at R_pitch - and a negative width silently produces a
        // negative A_groove and a negative AK_liquid.
        assert((wick.wickType <> ATHOS.Wicks.WickType.ScreenCoveredGrooves and
          wick.wickType <> ATHOS.Wicks.WickType.OpenGrooves) or
          wick.W_groove > 0, "HeatPipe: the grooves overlap - W_groove = pitch - t_land is not positive.
     N_g*t_land exceeds the circumference 2*pi*R_pitch. Reduce N_g or t_land, or check
     groovePitchRadius: the pitch is evaluated at R_pitch, which is NOT the groove mouth
     unless groovePitchRadius = Mouth.");
        // Per-cell copies of the wick (non-uniform section): the same checks on the local radii. A narrow cell can
        // make W_groove, A_liquid or AK_liquid non-positive even when the reference record is valid.
        for j in 1:n loop
          assert(uniformSection or (wick_x[j].A_liquid > 0 and wick_x[j].AK_liquid > 0 and wick_x[j].A_int_prime > 0),
            "HeatPipe: the wick of cell " + String(j) + " has a non-positive A_liquid, AK_liquid or A_int_prime
     (local diameters Dwick_i_x, Dwick_o_x, Dclad_i_x).");
          assert(uniformSection or (wick.wickType <> ATHOS.Wicks.WickType.ScreenCoveredGrooves and
            wick.wickType <> ATHOS.Wicks.WickType.OpenGrooves) or
            (wick_x[j].W_groove > 0 and wick.t_screen + wick.D_groove <= (Rwick_o_x[j] - Rwick_i_x[j])*(1 + 1e-9)),
            "HeatPipe: the grooved wick of cell " + String(j) + " is not valid: W_groove = pitch - t_land is not
     positive at the local radius, or t_screen + D_groove exceeds the local wick thickness.");
        end for;

        // ------------------------------------------------------------------
        // --- Thermal ports -> conduction part -----------------------------
        // ------------------------------------------------------------------
        connect(EvaporatorPort, wall.EvaporatorPort) annotation (Line(points={{-174,92},
                {-120,92},{-120,-45},{-60,-45}},                                                                         color={191,0,0}));
        connect(AdiabaticPort, wall.AdiabaticPort) annotation (Line(points={{0,92},{0,80},{-80,80},{-80,-55},{-60,-55}}, color={191,0,0}));
        connect(CondenserPort, wall.CondenserPort) annotation (Line(points={{174,-90},{120,-90},{120,-55},{60,-55}}, color={191,0,0}));

        // ------------------------------------------------------------------
        // --- Capillary limit ([H] Eqs. 28-35) -------------------
        // ------------------------------------------------------------------
        for j in 1:n loop
          Qdot[j] = sum(Q_ext[k]*dx[k] for k in 1:j);
        end for;

        // l_T, the wick SURFACE temperature (T2D[1, j] is the centre of the first radial cell).
        T_liq_ref = sum(l_T[j]*dx[j] for j in 1:n)/Lhp;

        // --- Inactive length ([H] Sec. 2.7) and wet-point anchor ---
        // Liquid density at the local wick-surface temperature (the Medium clamps it at Tm); vapour mass neglected
        // (SAFE-30 at 900 K: ~6e-6 kg against a 2.3e-2 kg excess).
        M_liq_wick = sum(Medium.LiquidDensity_fun(l_T[j])*A_liquid_x[j]*dx[j]*(if j <= n_ev then M_ev/M_ev_max else 1.0) for j in 1:n);
        M_excess = m_fluid - M_liq_wick;
        // The pool and the fixed inactive length L_ncg share the condenser: L_pool is clamped at Lcon - L_ncg, so that
        // the wall at Lhp - L_inactive never moves into the adiabatic section or the evaporator.
        L_pool = if not poolModel then 0 elseif uniformSection then noEvent(min(
          Lcon - L_ncg, max(0, M_excess)/(Medium.LiquidDensity_fun(l_T[n])*Acore)))
           else noEvent(min(
                Lcon - L_ncg,
                ATHOS.Components.Numerics.inactiveLength(
                  max(0, M_excess)/Medium.LiquidDensity_fun(l_T[n]),
                  Av_x,
                  dx)));
        L_inactive = L_pool + L_ncg;
        x_anchor = noEvent(min(L_open, Lhp - L_inactive));
        assert(not poolModel or m_fluid > 0, "HeatPipe: poolModel = true requires the working-fluid mass m_fluid");
        assert(not poolModel or noEvent((if uniformSection then max(0, M_excess)/(Medium.LiquidDensity_fun(l_T[n])*Acore)
          else ATHOS.Components.Numerics.inactiveLength(max(0, M_excess)/Medium.LiquidDensity_fun(l_T[n]), Av_x, dx))
          <= Lcon - L_ncg),
          "HeatPipe: the excess working fluid would fill more than the condenser length left free by L_ncg; L_pool is
     clamped at Lcon - L_ncg (L_inactive = L_pool + L_ncg never exceeds Lcon)",
          AssertionLevel.warning);
        assert(L_ncg >= 0 and L_ncg < Lcon, "HeatPipe: L_ncg must be in [0, Lcon)");

        (p_l,dpdz_l,u_l,dp_cap_max,dp_demand,jWet,x_wet,jAnchor,p_anchor) =
          ATHOS.Components.Numerics.liquidPressureAnchoredX(
                n=n,
                dx=dx,
                p_v=p,
                Qdot=Qdot,
                wick=wick,
                mu_l=Medium.LiquidViscosity_fun(T_liq_ref),
                rho_l=Medium.LiquidDensity_fun(T_liq_ref),
                h_lv=Medium.VaporEnthalpy_fun(T_liq_ref) -
            Medium.LiquidEnthalpy_fun(T_liq_ref),
                sigma_l=Medium.SurfaceTension_fun(T_liq_ref),
                g_x=g_x,
                x_a=x_anchor,
                A_liq=A_liquid_x,
                AK_liq=AK_liquid_x);

        capillaryMargin = dp_cap_max - dp_demand;

        if capillaryFeedback then
          // Continuous, event-free law: depletion by the evaporation rate weighted by s(-margin/dp_hyst), refill
          // weighted by s(margin/dp_hyst), s = C1 ramp. The inventory settles where the margin is ~0 (partial dry-out at the
          // limit) without cycling around the band, although it moves the pool front (anchor) and the dry-out lowers the
          // vapour pressure drop.
          der(M_ev) = ATHOS.Components.Numerics.smoothStep(-capillaryMargin/
            dp_hyst)*sum(-Gamma_int[j]*wick.A_int_prime*dx[j] for j in 1:n_ev)
             + ATHOS.Components.Numerics.smoothStep(capillaryMargin/dp_hyst)*(
            M_ev_max - M_ev)/tau_refill;
        else
          der(M_ev) = (M_ev_max - M_ev)/tau_refill;
        end if;

        f_dry = if capillaryFeedback then ATHOS.Wicks.dryoutFactor(M_ev,
          M_ev_max, dryoutFrac) else 1.0;

        annotation (
          Icon(coordinateSystem(grid={2,2}, extent={{-160,-100},{160,100}}),
              graphics={
              Text(
                extent={{-130,140},{142,106}},
                textString="%name",
                textColor={0,0,255}),
              Rectangle(
                extent={{-184,102},{-164,82}},
                lineColor={0,0,0},
                lineThickness=1),
              Line(
                points={{-164,92},{-112,92}},
                color={0,0,0},
                thickness=1),
              Line(
                points={{112,-90},{164,-90}},
                color={0,0,0},
                thickness=1),
              Rectangle(
                extent={{164,-80},{184,-100}},
                lineColor={0,0,0},
                lineThickness=1),     Bitmap(extent={{-202,-84},{202,84}},
                  fileName="modelica://ATHOS/HP_Component_Image.svg")}),
          Diagram(coordinateSystem(grid={2,2}, extent={{-160,-100},{160,100}})),
          Documentation(info="<html>
<p>Common part of the assembled liquid-conduction, vapour-flow (LCVF) heat pipes [H]. It owns everything that does not depend on the
  vapour model:</p>
  <ul>
    <li>geometry and axial mesh (<code>PartialGeometry</code>);</li>
    <li>the wick record, the ONLY description of the capillary structure;</li>
    <li>the thermal ports, connected to the conduction part <code>wall</code>;</li>
    <li>the capillary limit and the evaporator dry-out ([H] Sec. 2.6);</li>
    <li>the inactive length (condenser pool from the inventory, plus a fixed L_ncg; [H] Sec. 2.7) and the
    wet-point anchor of the capillary limit.</li>
  </ul>
  <p>An extending model adds a vapour core, defines the vapour field (T, rho, u, p, Gamma_int) and closes the coupling:</p>
  <pre>
  connect(vapour.InterfacePort, wall.InterfacePort);   // T = l_T, Q_flow = q_int_l*A'*dx
  connect(vapour.q_prime_adv, wall.q_prime_adv);       // -Gamma*A'*E_l  [W/m]
  p = vapour.p;
  Gamma_int = vapour.Gamma_int;
  L_open = vapour.L_open;   // or L_open = Lhp for a core without moving walls
  // and vapour(f_dry = f_dry, L_inactive = L_inactive) in the declaration (moving-wall cores)
  </pre>
  <h4>Where the wick enters</h4>
  <table border=\"1\">
    <tr><th>Record field</th><th>Used by</th></tr>
    <tr><td>porosity</td><td>k2D and rho*c of the wick layer (wall)</td></tr>
    <tr><td>A_int_prime</td><td>mass source, momentum sink, energy source (vapour core), interface BC (wall)</td></tr>
    <tr><td>A_liquid</td><td>liquid velocity u_l, evaporator inventory M_ev_max</td></tr>
    <tr><td>AK_liquid</td><td>liquid pressure gradient (capillary limit)</td></tr>
    <tr><td>r_eff</td><td>available capillary head 2*sigma/r_eff</td></tr>
  </table>
  <h4>Pool and wet point</h4>
  <p><code>M_liq_wick</code> is the liquid that fills wick and annulus at the local temperature; the excess
  <code>M_excess = m_fluid - M_liq_wick</code> (vapour neglected) fills the core cross-section at the condenser end
  over <code>L_pool = M_excess/(rho_l(l_T[n]) Acore)</code>. This full-section plug is the approximation of [H]; under gravity a real horizontal pool stratifies (sodium capillary length ~4.5 mm against a core radius of
  several mm), so the actual pool is longer and thinner. The vapour core is walled at
  <code>Lhp - L_inactive</code>, with <code>L_inactive = L_pool + L_ncg</code>; L_pool is clamped at Lcon - L_ncg (with a
  warning), so the inactive length never exceeds the condenser. The liquid pressure is anchored (wet point) at
  <code>x_anchor = min(L_open, Lhp - L_inactive)</code>: the pool surface is flat, and during a frozen startup the
  liquid can only return from the molten, open region. Cells beyond the anchor add nothing to the capillary demand.</p>
  <p>Possible extensions: beyond the pool surface the core is in reality full of liquid, while in the model it holds only
closed vapour cells, empty for the energy balance, so the axial conduction through the pool liquid is missing and the
pool region is probably colder than in reality. The heat capacity of the pool liquid is also missing; it is small
compared with that of the wall and matters only in transients.</p>
  <h4>Variable cross-section</h4>
  <p>The per-cell diameters of PartialGeometry (default: the scalar ones) are passed to the wall and to the vapour core;
  HeatPipe2Eqs and HeatPipe3Eqs accept a non-uniform section (the other heat pipes assert it). A per-cell copy of the wick record
  (<code>wick_x</code>) gives the local liquid areas: the evaporator inventory, the pool length (the excess liquid fills
  the core from the end cap, cell by cell) and the liquid pressure drop of the capillary limit use them. External
  boundary conditions must use the local outer radius <code>Rclad_o_x</code>. The analytic estimates of
  <code>limits</code> keep the reference section and wick record (see OperatingLimits.LimitMonitor); the local
  indicators (Mach, Weber) and the mechanistic capillary margin use the per-cell field and areas.</p>
  <h4>dp_vapour and dp_liquid</h4>
  <p><code>dp_demand = dp_vapour + dp_liquid</code> whenever the wet point sits at the anchor; check
  <code>x_wet</code> if it does not.</p>
<h4>Ports and sign convention</h4>
<p><code>EvaporatorPort[n_ev]</code>, <code>AdiabaticPort[n_ad]</code> and <code>CondenserPort[n_con]</code> are heat
ports on the OUTER surface of the pipe (cladding outer radius), one per axial cell. Their temperature is the surface
temperature <code>T_o</code>; their heat flow is positive into the heat pipe and is the total of <code>n_HP</code>
identical pipes in parallel (each pipe receives <code>Q_flow/n_HP</code>). Unconnected ports are adiabatic.</p>
<h4>Initialization</h4>
<p><code>steadyState_init = true</code> starts from the steady state (<code>T_start</code> is only the initial guess of
the wall); <code>false</code> starts uniformly at <code>T_start</code> with the vapour saturated and at rest. With a
prescribed heat flux at both ends the steady problem is under-determined (a uniform temperature shift is a null
direction): use steady initialization only when a boundary condition fixes the temperature level.</p>
<h4>Main outputs</h4>
<ul>
<li>vapour field <code>T</code>, <code>p</code>, <code>rho</code>, <code>u</code>, <code>Gamma_int</code> (defined by the
extending model); wall field <code>T2D[nR, n]</code>, surface temperatures <code>T_o</code> and <code>l_T</code>;</li>
<li>capillary limit: <code>p_l</code>, <code>dp_cap_max</code>, <code>dp_demand</code>, <code>capillaryMargin</code>
(negative: limit exceeded), wet point <code>x_wet</code>, evaporator inventory <code>M_ev</code>;</li>
<li>inactive length: <code>L_pool</code>, <code>L_inactive</code>, <code>L_open</code>;</li>
<li>operating limits: component <code>limits</code>
(<a href=\"modelica://ATHOS.OperatingLimits.LimitMonitor\">OperatingLimits.LimitMonitor</a>).</li>
</ul>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
</table>
</html>"));
      end PartialHeatPipe;

      annotation (Documentation(info="<html>
<p>Base classes of the components: <a href=\"modelica://ATHOS.Components.BaseClasses.PartialGeometry\">PartialGeometry</a>
(geometry and axial mesh, inherited by every heat pipe and part) and
<a href=\"modelica://ATHOS.Components.BaseClasses.PartialHeatPipe\">PartialHeatPipe</a> (common part of the LCVF heat
pipes).</p>
</html>"));
    end BaseClasses;

    package Types "Enumerations of the heat-pipe components"
      extends Modelica.Icons.TypesPackage;
      type WallSwitching = enumeration(
          Smooth "Event-free C1 ramp of the cell activity in the Knudsen transition band",
          Hysteresis "Activity 0/1 with hysteresis: opens at Kn_th/r_Kn, closes at Kn_th (one event per switch)")
        "Switching law of the moving interior wall (startup)"
        annotation (Documentation(info="<html>
<ul>
<li><code>Smooth</code>: event-free C1 ramp of the cell activity w in the Knudsen transition band;</li>
<li><code>Hysteresis</code> (default of the heat pipes): activity 0/1, the wall opens at Kn<sub>th</sub>/r<sub>Kn</sub>
and closes at Kn<sub>th</sub>, one event per switch (binary wall as [H]).</li>
</ul>
<p>Used by the vapour cores with <code>startup = true</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
</table>
</html>"));
      annotation (Documentation(info="<html>
<p>Enumerations used by the components.</p>
</html>"));
    end Types;

    package Numerics
      "Numerics of the vapour cores and of the capillary limit"
      extends Modelica.Icons.FunctionsPackage;
      import SI = Modelica.Units.SI;

      function limitedSlope
        "van Albada slope limiter (differentiable, event-free)"
        extends Modelica.Icons.Function;
        input Real a "One-sided slope (left)";
        input Real b "One-sided slope (right)";
        input Real eps "Small dimensional guard";
        output Real s "Limited slope";
      algorithm
        s := (a*(b^2 + eps^2) + b*(a^2 + eps^2))/(a^2 + b^2 + 2*eps^2);
        annotation (Documentation(info="<html>
<p>Returns the limited slope of the MUSCL reconstruction from the two one-sided slopes a and b with the van Albada
limiter [vA], in slope form with the regularization eps<sup>2</sup>:</p>
<blockquote><pre>
s = (a (b^2 + eps^2) + b (a^2 + eps^2))/(a^2 + b^2 + 2 eps^2)
</pre></blockquote>
<p>For a b &gt; 0 it is a smooth average of a and b bounded by them (s = a = b for equal slopes); for b = 0 (a wall
face, weighted by phi in the cores) s = a eps<sup>2</sup>/(a<sup>2</sup> + 2 eps<sup>2</sup>), negligible. The function
is differentiable everywhere. It is used instead of the van Leer limiter
s = (sign(a) + sign(b)) |a| |b|/(|a| + |b| + eps) ([LV] Eq. (6.39b), p. 115, with Eqs. (6.34)-(6.35), p. 114), which is
zero at an extremum and whose derivative jumps there (from 0 to about 2): where a profile is nearly flat the one-sided
slopes change sign repeatedly ('limiter chatter') and the Jacobian of the semi-discrete system changes at each sign
change. Non-differentiable limiters are known to stall the convergence to steady state ([V]; [BAM] Sec. I). Unlike van Leer, van Albada does not vanish at an extremum (a b &lt; 0): it allows a small
overshoot of the face values there.</p>
<p>The vapour cores pass one-sided slopes over the distance between the cell centres, as on a non-uniform grid in
[LV] Sec. 6.17.1, Eq. (6.75), p. 127, limit the primitive variables and extrapolate them by dx/2 to the faces as in the
MUSCL sequence of [FS] Appendix B, p. 175 (without its half-step predictor: the cores are semi-discrete, [LV]
Sec. 10.4). The dimensional guard <code>eps</code> avoids the division by zero for a = b = 0. No events are
generated.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[LV]</td>
    <td valign=\"top\">R.J. LeVeque, <em>Finite Volume Methods for Hyperbolic Problems</em>, Cambridge University Press, 2002. <a href=\"https://doi.org/10.1017/CBO9780511791253\">doi:10.1017/CBO9780511791253</a></td></tr>
<tr><td valign=\"top\">[FS]</td>
    <td valign=\"top\">D. Furfaro, R. Saurel, <em>A simple HLLC-type Riemann solver for compressible non-equilibrium two-phase flows</em>, Computers &amp; Fluids 111 (2015) 159-178. <a href=\"https://doi.org/10.1016/j.compfluid.2015.01.016\">doi:10.1016/j.compfluid.2015.01.016</a></td></tr>
<tr><td valign=\"top\">[vA]</td>
    <td valign=\"top\">G.D. van Albada, B. van Leer, W.W. Roberts Jr., <em>A comparative study of computational methods in cosmic gas dynamics</em>, Astronomy and Astrophysics 108 (1982) 76-84.</td></tr>
<tr><td valign=\"top\">[V]</td>
    <td valign=\"top\">V. Venkatakrishnan, <em>Convergence to steady state solutions of the Euler equations on unstructured grids with limiters</em>, Journal of Computational Physics 118 (1995) 120-130. <a href=\"https://doi.org/10.1006/jcph.1995.1084\">doi:10.1006/jcph.1995.1084</a></td></tr>
<tr><td valign=\"top\">[BAM]</td>
    <td valign=\"top\">M. Berger, M.J. Aftosmis, S.M. Murman, <em>Analysis of slope limiters on irregular grids</em>, NASA Technical Reports Server 20050182793, 2005.</td></tr>
</table>
</html>"));
      end limitedSlope;

      function smoothStep "C1 ramp from 0 to 1"
        extends Modelica.Icons.Function;
        input Real x;
        output Real y;
      algorithm
        y := if x <= 0 then 0 elseif x >= 1 then 1 else x*x*(3 - 2*x);
        annotation (smoothOrder=1,
          Documentation(info="<html>
<p>Returns 0 for x &le; 0, 1 for x &ge; 1 and x<sup>2</sup> (3 - 2x) in between: continuous with its first derivative, no events. Used for the smooth switches of the components (dry-out, inventory, startup exchange).</p>
</html>"));
      end smoothStep;

      function wallPressure
        "Wall pressure from the mirror-state Riemann problem"
        extends Modelica.Icons.Function;
        input SI.Density rho "Density next to the wall";
        input SI.Velocity u_n "Velocity component TOWARDS the wall";
        input SI.Pressure p "Pressure next to the wall";
        input SI.Velocity c "Sound speed";
        input SI.Pressure p_min "Positivity floor";
        input SI.Velocity u_eps = 0
          "> 0: |u_n| replaced by sqrt(u_n^2 + u_eps^2) (C-infinity in u_n; p_w = p still holds at u_n = 0). 0: exact |u_n|";
        output SI.Pressure p_w "Wall pressure (momentum flux through the wall)";
      algorithm
        p_w := max(p_min, p + rho*u_n*(u_n + (if u_eps > 0 then sqrt(u_n^2 + u_eps^2) else abs(u_n)) + c));
        annotation (Documentation(info="<html>
<p>Returns the momentum flux through a wall from the Riemann problem between the state next to the wall and its
mirror state (same rho, p, c; opposite normal velocity), [B] Sec. 4.3, p. 3806; the mirror state is the solid-wall
ghost state of [LV] Sec. 7.3.3, Eq. (7.16), p. 137. LLF, HLL and HLLC all give the same result,</p>
<blockquote><pre>
p* = p + rho u_n (u_n + |u_n| + c)
</pre></blockquote>
<p>with zero mass and energy flux; u<sub>n</sub> is the velocity towards the wall (u<sub>n</sub> &gt; 0 compression,
&lt; 0 expansion). The result is floored at <code>p_min</code>, since the expansion branch p - rho c |u<sub>n</sub>| would
become negative for |u<sub>n</sub>| &gt; p/(rho c). With <code>u_eps</code> &gt; 0, |u<sub>n</sub>| is replaced by
sqrt(u<sub>n</sub><sup>2</sup> + u<sub>eps</sub><sup>2</sup>) (smooth in u<sub>n</sub>; p<sub>w</sub> = p still holds at
u<sub>n</sub> = 0). Used at the closed faces of the vapour cores with <code>startup = true</code>.</p>
<p>Derivation (not written out in [B]): with the left state (rho, u<sub>n</sub>, p) and the mirror state
(rho, -u<sub>n</sub>, p) the LLF flux of [LV] Eq. (12.12), p. 233, with lambda = |u<sub>n</sub>| + c gives zero mass
flux and the momentum flux rho u<sub>n</sub><sup>2</sup> + p + lambda rho u<sub>n</sub>, i.e. p*; HLL and HLLC with the
Davis speeds S = -/+(|u<sub>n</sub>| + c) give the same value. The smoothing <code>u_eps</code> and the floor
<code>p_min</code> are choices of ATHOS (no reference).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[LV]</td>
    <td valign=\"top\">R.J. LeVeque, <em>Finite Volume Methods for Hyperbolic Problems</em>, Cambridge University Press, 2002. <a href=\"https://doi.org/10.1017/CBO9780511791253\">doi:10.1017/CBO9780511791253</a></td></tr>
<tr><td valign=\"top\">[B]</td>
    <td valign=\"top\">R.A. Berry, R. Saurel, O. Le Metayer, <em>The Discrete Equation Method (DEM) for Fully Compressible, Two-Phase Flows in Ducts of Spatially Varying Cross-Section</em>, Nuclear Engineering and Design 240(11) (2010) 3797-3818. <a href=\"https://doi.org/10.1016/j.nucengdes.2010.08.003\">doi:10.1016/j.nucengdes.2010.08.003</a></td></tr>
</table>
</html>"));
      end wallPressure;

      function liquidPressureAnchored
        "Liquid pressure and capillary demand with the wet point at a given cell"
        extends Modelica.Icons.Function;
        input Integer n "Number of axial cells";
        input SI.Length dx[n] "Axial cell widths (may be non-uniform)";
        input SI.Pressure p_v[n] "Vapour pressure distribution";
        input SI.Power Qdot[n] "Cumulative axial heat rate at each cell";
        input ATHOS.Wicks.WickGeometry wick
          "Supplies A_liquid, AK_liquid, r_eff";
        input SI.DynamicViscosity mu_l;
        input SI.Density rho_l;
        input SI.SpecificEnthalpy h_lv;
        input SI.SurfaceTension sigma_l;
        input SI.Acceleration g_x = 0 "Gravity along +x (evaporator -> condenser)";
        input SI.Area A_liq[n] = fill(wick.A_liquid, n) "Per-cell liquid flow area (variable section)";
        input Real AK_liq[n](each unit="m4") = fill(wick.AK_liquid, n) "Per-cell liquid hydraulic conductance";
        input Integer jA = n "Anchor (wet point) cell, 1..n";
        output SI.Pressure p_l[n] "Liquid pressure distribution";
        output Real dpdx[n](each unit="Pa/m") "Liquid pressure gradient";
        output SI.Velocity u_l[n] "Liquid velocity (positive towards the evaporator)";
        output SI.Pressure dp_cap_max "2 sigma/r_eff";
        output SI.Pressure dp_demand "max(p_v - p_l)";
        output Integer jWet "Index of the wet point";
        output SI.Length x_wet "Axial coordinate of the wet point";
      protected
        Integer ja;
        Boolean inContact "Still inside the contiguous contact region, scanning upstream";
        Integer jj;
      algorithm
        ja := max(1, min(n, jA));
        for j in 1:n loop
          u_l[j] := Qdot[j]/(h_lv*rho_l*A_liq[j]);
          dpdx[j] := mu_l*Qdot[j]/(h_lv*rho_l*AK_liq[j]) + rho_l*g_x;
        end for;
        // p_l = p_v at the anchor and beyond it (pool / closed region); sweep upstream clamping to p_v (a convex
        // meniscus is unstable), trapezoid between cell centres - as the original function.
        // (loops with fixed bounds and the anchor in the condition: equivalent, and friendlier to tools that
        // expand loops at translation)
        p_l := p_v;
        for k in 1:n - 1 loop
          jj := n - k;
          if jj < ja then
            p_l[jj] := min(p_l[jj + 1] - 0.25*(dpdx[jj] + dpdx[jj + 1])*(dx[jj] + dx[jj + 1]), p_v[jj]);
          end if;
        end for;
        // Wet point: most upstream station of the contiguous contact region that starts at the anchor
        jWet := ja;
        inContact := true;
        for k in 1:n - 1 loop
          jj := ja - k;
          if jj >= 1 and inContact then
            if p_v[jj] - p_l[jj] <= 1e-9*max(abs(p_v[jj]), 1) then
              jWet := jj;
            else
              inContact := false;
            end if;
          end if;
        end for;
        x_wet := 0;
        for j in 1:n loop
          if j < jWet then
            x_wet := x_wet + dx[j];
          elseif j == jWet then
            x_wet := x_wet + dx[j]/2;
          end if;
        end for;
        dp_cap_max := 2*sigma_l/wick.r_eff;
        dp_demand := max(p_v[j] - p_l[j] for j in 1:n);
        annotation (Documentation(info="<html>
<p>Same as <a href=\"modelica://ATHOS.Wicks.liquidPressureDistribution\">Wicks.liquidPressureDistribution</a> ([H]
Sec. 2.6), with the wet point anchored at the cell <code>jA</code> (the front of the condenser pool or of the open
vapour region) instead of the condenser end cap. Cells beyond jA are inactive: p<sub>l</sub> = p<sub>v</sub> there, so
they add nothing to the demand. jA = n reproduces the original function exactly. Per-cell liquid areas and
conductances are accepted (variable section).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
</table>
</html>"));
      end liquidPressureAnchored;

      function liquidPressureAnchoredX
        "Liquid pressure and capillary demand with the wet point at a position x"
        extends Modelica.Icons.Function;
        input Integer n "Number of axial cells";
        input SI.Length dx[n] "Axial cell widths";
        input SI.Pressure p_v[n] "Vapour pressure distribution";
        input SI.Power Qdot[n] "Cumulative axial heat rate at each cell";
        input ATHOS.Wicks.WickGeometry wick
          "Supplies A_liquid, AK_liquid, r_eff";
        input SI.DynamicViscosity mu_l;
        input SI.Density rho_l;
        input SI.SpecificEnthalpy h_lv;
        input SI.SurfaceTension sigma_l;
        input SI.Acceleration g_x = 0 "Gravity along +x (evaporator -> condenser)";
        input SI.Area A_liq[n] = fill(wick.A_liquid, n) "Per-cell liquid flow area (variable section)";
        input Real AK_liq[n](each unit="m4") = fill(wick.AK_liquid, n) "Per-cell liquid hydraulic conductance";
        input SI.Length x_a "Wet-point position (axial coordinate from the evaporator end cap)";
        output SI.Pressure p_l[n] "Liquid pressure distribution";
        output Real dpdx[n](each unit="Pa/m") "Liquid pressure gradient";
        output SI.Velocity u_l[n] "Liquid velocity";
        output SI.Pressure dp_cap_max "2 sigma/r_eff";
        output SI.Pressure dp_demand "max(p_v - p_l) of the blended p_l";
        output Integer jWet "Wet point index (of the nearer anchor)";
        output SI.Length x_wet "Wet point position (of the nearer anchor)";
        output Real jA "Cell of the nearer anchor (Real, diagnostic)";
        output SI.Pressure p_a "Vapour pressure interpolated at the anchor";
      protected
        SI.Length xl "Upstream face of the current cell";
        Integer k "Cell containing x_a (front cell)";
        Real theta "Open fraction of the front cell = weight of the anchor at k";
        SI.Pressure pl1[n], pl2[n];
        Real d1[n], d2[n];
        SI.Velocity u1[n], u2[n];
        SI.Pressure cm1, cm2, dm1, dm2;
        Integer jw1, jw2;
        SI.Length xw1, xw2;
      algorithm
        k := 1;
        xl := 0;
        theta := 1;
        for j in 1:n loop
          if xl < x_a then
            k := j;
            theta := min(1, max(0, (x_a - xl)/dx[j]));
          end if;
          xl := xl + dx[j];
        end for;
        if theta > 1 - 1e-9 then
          theta := 1;
        end if;
        (pl2, d2, u2, cm2, dm2, jw2, xw2) := liquidPressureAnchored(n=n, dx=dx, p_v=p_v, Qdot=Qdot, wick=wick, mu_l=mu_l, rho_l=rho_l, h_lv=h_lv,
          sigma_l=sigma_l, g_x=g_x, A_liq=A_liq, AK_liq=AK_liq, jA=k);
        (pl1, d1, u1, cm1, dm1, jw1, xw1) := liquidPressureAnchored(n=n, dx=dx, p_v=p_v, Qdot=Qdot, wick=wick, mu_l=mu_l, rho_l=rho_l, h_lv=h_lv,
          sigma_l=sigma_l, g_x=g_x, A_liq=A_liq, AK_liq=AK_liq, jA=max(1, k - 1));
        p_l := theta*pl2 + (1 - theta)*pl1;
        p_a := theta*p_v[k] + (1 - theta)*p_v[max(1, k - 1)];
        dpdx := d2;
        u_l := u2;
        dp_cap_max := cm2;
        dp_demand := max(p_v[j] - p_l[j] for j in 1:n);
        if theta >= 0.5 then
          jWet := jw2;
          x_wet := xw2;
          jA := k;
        else
          jWet := jw1;
          x_wet := xw1;
          jA := max(1, k - 1);
        end if;
        annotation (Documentation(info="<html>
<p><a href=\"modelica://ATHOS.Components.Numerics.liquidPressureAnchored\">liquidPressureAnchored</a> with the wet
point at a continuous position <code>x_a</code>. With j the cell containing x<sub>a</sub> and
f = (x<sub>a</sub> - x<sub>left,j</sub>)/dx<sub>j</sub> its open fraction, p<sub>l</sub> is the blend
f p<sub>l</sub>(anchor j) + (1 - f) p<sub>l</sub>(anchor j - 1): continuous when x<sub>a</sub> crosses a face, never
anchored on a fully inactive (pool) cell, and identical to the anchor at cell j when x<sub>a</sub> lies on its
downstream face. This is the function called by
<a href=\"modelica://ATHOS.Components.BaseClasses.PartialHeatPipe\">PartialHeatPipe</a>.</p>
</html>"));
      end liquidPressureAnchoredX;

      function inactiveLength
        "Length occupied by a liquid volume filling the vapour core from the condenser end"
        extends Modelica.Icons.Function;
        input SI.Volume V;
        input SI.Area A[:];
        input SI.Length dx[size(A, 1)];
        output SI.Length L;
      protected
        SI.Volume Vr;
        Boolean full;
      algorithm
        L := 0;
        Vr := max(0, V);
        full := false;
        for k in 1:size(A, 1) loop
          if not full then
            if Vr >= A[size(A, 1) + 1 - k]*dx[size(A, 1) + 1 - k] then
              L := L + dx[size(A, 1) + 1 - k];
              Vr := Vr - A[size(A, 1) + 1 - k]*dx[size(A, 1) + 1 - k];
            else
              L := L + Vr/A[size(A, 1) + 1 - k];
              full := true;
            end if;
          end if;
        end for;
        annotation (Documentation(info="<html>
<p>Returns the length, from the condenser end cap, that a liquid volume V occupies when it fills the
cross-section of the vapour core cell by cell (areas A[n], widths dx[n]). Used for the condenser pool of the inactive
length ([H] Sec. 2.7).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
</table>
</html>"));
      end inactiveLength;

      package Saturated2Eqs
        "Numerical fluxes of the saturated 2-equation vapour system"
        extends Modelica.Icons.FunctionsPackage;
        import SI = Modelica.Units.SI;

        partial function PartialNumFlux
          "Interface of a numerical flux of the 2-equation system"
          extends Modelica.Icons.Function;
          input SI.Density rhoL_in;
          input SI.Velocity uL_in;
          input SI.Pressure pL_in;
          input SI.Velocity cL_in;
          input SI.Density rhoR_in;
          input SI.Velocity uR_in;
          input SI.Pressure pR_in;
          input SI.Velocity cR_in;
          output Real F_rho_out "Mass flux";
          output Real F_rhou_out "Momentum flux";
          annotation (Documentation(info="<html>
<p>Inputs: reconstructed left and right states (rho, u, p, c) at a face. Outputs: mass and momentum fluxes.</p>
</html>"));
        end PartialNumFlux;

        function LLF_Flux "Local Lax-Friedrichs (Rusanov) flux"
          extends PartialNumFlux;
        protected
          Real lam;
        algorithm
          lam := max(abs(uL_in) + cL_in, abs(uR_in) + cR_in);
          F_rho_out := 0.5*(rhoL_in*uL_in + rhoR_in*uR_in) - 0.5*lam*(rhoR_in - rhoL_in);
          F_rhou_out := 0.5*(rhoL_in*uL_in^2 + pL_in + rhoR_in*uR_in^2 + pR_in) - 0.5*lam*(rhoR_in*uR_in - rhoL_in*uL_in);
          annotation (Documentation(info="<html>
<blockquote><pre>
F = (F(U_L) + F(U_R))/2 - lambda (U_R - U_L)/2,   lambda = max(|u_L| + c_L, |u_R| + c_R)
</pre></blockquote>
<p>Local Lax-Friedrichs (Rusanov) flux, [LV] Sec. 12.5, Eqs. (12.12)-(12.13), p. 233, with the local speed lambda =
max(|u<sub>L</sub>| + c<sub>L</sub>, |u<sub>R</sub>| + c<sub>R</sub>), the Rusanov speed of [FS] Sec. 4.1, p. 163. The wave
speed of this system is the saturated one, c<sub>sat</sub> (formulation of ATHOS, no reference). More dissipative than <code>HLL_Flux</code> (default of the
2-equation core).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[LV]</td>
    <td valign=\"top\">R.J. LeVeque, <em>Finite Volume Methods for Hyperbolic Problems</em>, Cambridge University Press, 2002. <a href=\"https://doi.org/10.1017/CBO9780511791253\">doi:10.1017/CBO9780511791253</a></td></tr>
<tr><td valign=\"top\">[FS]</td>
    <td valign=\"top\">D. Furfaro, R. Saurel, <em>A simple HLLC-type Riemann solver for compressible non-equilibrium two-phase flows</em>, Computers &amp; Fluids 111 (2015) 159-178. <a href=\"https://doi.org/10.1016/j.compfluid.2015.01.016\">doi:10.1016/j.compfluid.2015.01.016</a></td></tr>
</table>
</html>"));
        end LLF_Flux;

        function LLF_FluxSmooth
          "Local Lax-Friedrichs flux with smooth wave-speed estimates"
          extends Modelica.Icons.Function;
          extends PartialNumFlux;
          input SI.Velocity u_eps = 1e-2 "Smoothing of |u|";
          input SI.Velocity c_eps = 1 "Smoothing of max(lambda_L, lambda_R)";
        protected
          Real lamL, lamR, lam;
        algorithm
          lamL := sqrt(uL_in^2 + u_eps^2) + cL_in;
          lamR := sqrt(uR_in^2 + u_eps^2) + cR_in;
          lam := 0.5*(lamL + lamR + sqrt((lamL - lamR)^2 + c_eps^2));
          F_rho_out := 0.5*(rhoL_in*uL_in + rhoR_in*uR_in) - 0.5*lam*(rhoR_in - rhoL_in);
          F_rhou_out := 0.5*(rhoL_in*uL_in^2 + pL_in + rhoR_in*uR_in^2 + pR_in) - 0.5*lam*(rhoR_in*uR_in - rhoL_in*uL_in);
          annotation (Documentation(info="<html>
<p>Modification of ATHOS (no reference) of the LLF flux of [LV] Eq. (12.12), p. 233: |u| replaced by
sqrt(u<sup>2</sup> + u<sub>eps</sub><sup>2</sup>) and
max(a, b) by (a + b + sqrt((a - b)<sup>2</sup> + c<sub>eps</sub><sup>2</sup>))/2. The standard LLF is only Lipschitz in
u at u = 0 and where the two wave speeds cross; with velocities at noise level around zero (a face that has just
opened) every sign change is a kink of the right-hand side. This version is infinitely differentiable; the extra
dissipation is at most u<sub>eps</sub> + c<sub>eps</sub>/2. Flux at the open faces of the 2-equation core with
<code>startup = true</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[LV]</td>
    <td valign=\"top\">R.J. LeVeque, <em>Finite Volume Methods for Hyperbolic Problems</em>, Cambridge University Press, 2002. <a href=\"https://doi.org/10.1017/CBO9780511791253\">doi:10.1017/CBO9780511791253</a></td></tr>
</table>
</html>"));
        end LLF_FluxSmooth;

        function HLL_Flux
          "HLL flux of the 2-equation system"
          extends PartialNumFlux;
        protected
          Real SL, SR;
          Real FLr, FRr, FLm, FRm;
        algorithm
          SL := min(uL_in - cL_in, uR_in - cR_in);
          SR := max(uL_in + cL_in, uR_in + cR_in);
          FLr := rhoL_in*uL_in;
          FRr := rhoR_in*uR_in;
          FLm := rhoL_in*uL_in^2 + pL_in;
          FRm := rhoR_in*uR_in^2 + pR_in;
          if SL >= 0 then
            F_rho_out := FLr;
            F_rhou_out := FLm;
          elseif SR <= 0 then
            F_rho_out := FRr;
            F_rhou_out := FRm;
          else
            F_rho_out := (SR*FLr - SL*FRr + SL*SR*(rhoR_in - rhoL_in))/(SR - SL);
            F_rhou_out := (SR*FLm - SL*FRm + SL*SR*(rhoR_in*uR_in - rhoL_in*uL_in))/(SR - SL);
          end if;
          annotation (Documentation(info="<html>
<p>HLL flux [HLL]: two waves S<sub>L</sub>, S<sub>R</sub> and one intermediate state fixed by conservation ([LV]
Sec. 15.3.7, Eqs. (15.58)-(15.59), p. 328); the flux is F = F(U<sub>L</sub>) + A<sup>-</sup>Delta U ([LV] Eq. (4.55), p. 84)
with the fluctuation A<sup>-</sup>Delta U = S<sub>L</sub> (U<sub>hat</sub> - U<sub>L</sub>) for S<sub>L</sub> &lt; 0 &lt;
S<sub>R</sub> ([LV] Eq. (15.10), p. 315), which gives the formula below. Wave speeds: the Davis estimates [D], as in [FS]
Sec. 4.1, p. 163, S<sub>L</sub> = min(u<sub>L</sub> - c<sub>L</sub>,
u<sub>R</sub> - c<sub>R</sub>), S<sub>R</sub> = max(u<sub>L</sub> + c<sub>L</sub>, u<sub>R</sub> + c<sub>R</sub>):</p>
<blockquote><pre>
F = (S_R F(U_L) - S_L F(U_R) + S_L S_R (U_R - U_L))/(S_R - S_L)   for S_L &lt; 0 &lt; S_R
</pre></blockquote>
<p>and the upwind flux otherwise. For the barotropic 2x2 system there is no contact wave, so HLLC [TSS] degenerates to
HLL. Default flux of the 2-equation core with <code>startup = false</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[FS]</td>
    <td valign=\"top\">D. Furfaro, R. Saurel, <em>A simple HLLC-type Riemann solver for compressible non-equilibrium two-phase flows</em>, Computers &amp; Fluids 111 (2015) 159-178. <a href=\"https://doi.org/10.1016/j.compfluid.2015.01.016\">doi:10.1016/j.compfluid.2015.01.016</a></td></tr>
<tr><td valign=\"top\">[HLL]</td>
    <td valign=\"top\">A. Harten, P.D. Lax, B. van Leer, <em>On upstream differencing and Godunov-type schemes for hyperbolic conservation laws</em>, SIAM Review 25(1) (1983) 35-61. <a href=\"https://doi.org/10.1137/1025002\">doi:10.1137/1025002</a></td></tr>
<tr><td valign=\"top\">[D]</td>
    <td valign=\"top\">S.F. Davis, <em>Simplified second-order Godunov-type methods</em>, SIAM Journal on Scientific and Statistical Computing 9 (1988) 445.</td></tr>
<tr><td valign=\"top\">[LV]</td>
    <td valign=\"top\">R.J. LeVeque, <em>Finite Volume Methods for Hyperbolic Problems</em>, Cambridge University Press, 2002. <a href=\"https://doi.org/10.1017/CBO9780511791253\">doi:10.1017/CBO9780511791253</a></td></tr>
<tr><td valign=\"top\">[TSS]</td>
    <td valign=\"top\">E.F. Toro, M. Spruce, W. Speares, <em>Restoration of the contact surface in the HLL-Riemann solver</em>, Shock Waves 4 (1994) 25-34.</td></tr>
</table>
</html>"));
        end HLL_Flux;
        annotation (Documentation(info="<html>
<p>Numerical fluxes of the barotropic 2x2 system of the saturated vapour core (mass and momentum,
p = p<sub>sat</sub>(T), rho = rho<sub>sat</sub>(T)). The wave speeds use the saturated characteristic speed
(<code>Medium.VaporSoundSpeedSat_fun</code>). The system has no contact wave, so HLLC degenerates to HLL.</p>
</html>"));
      end Saturated2Eqs;

      package Euler3Eqs
        "Numerical fluxes of the compressible 3-equation vapour system"
        extends Modelica.Icons.FunctionsPackage;
        import SI = Modelica.Units.SI;

        partial function PartialNumFlux
          "Interface of a numerical flux of the 3-equation system"
          extends Modelica.Icons.Function;
          input SI.Density rhoL_in;
          input SI.Velocity uL_in;
          input SI.Pressure pL_in;
          input SI.SpecificEnergy EL_in;
          input SI.Velocity cL_in;
          input SI.Density rhoR_in;
          input SI.Velocity uR_in;
          input SI.Pressure pR_in;
          input SI.SpecificEnergy ER_in;
          input SI.Velocity cR_in;
          output Real F_rho_out "Mass flux";
          output Real F_rhou_out "Momentum flux";
          output Real F_rhoE_out "Energy flux";
          annotation (Documentation(info="<html>
<p>Inputs: reconstructed left and right states (rho, u, p, E, c) at a face. Outputs: mass, momentum and energy fluxes.</p>
</html>"));
        end PartialNumFlux;

        function LLF_Flux "Local Lax-Friedrichs (Rusanov) flux"
          extends PartialNumFlux;
        protected
          Real lam;
        algorithm
          lam := max(abs(uL_in) + cL_in, abs(uR_in) + cR_in);
          F_rho_out := 0.5*(rhoL_in*uL_in + rhoR_in*uR_in) - 0.5*lam*(rhoR_in - rhoL_in);
          F_rhou_out := 0.5*(rhoL_in*uL_in^2 + pL_in + rhoR_in*uR_in^2 + pR_in) - 0.5*lam*(rhoR_in*uR_in - rhoL_in*uL_in);
          F_rhoE_out := 0.5*(uL_in*(rhoL_in*EL_in + pL_in) + uR_in*(rhoR_in*ER_in + pR_in)) - 0.5*lam*(rhoR_in*ER_in - rhoL_in*EL_in);
          annotation (Documentation(info="<html>
<p>Local Lax-Friedrichs (Rusanov) flux of the Euler equations, [LV] Sec. 12.5, Eqs. (12.12)-(12.13), p. 233, with
lambda = max(|u<sub>L</sub>| + c<sub>L</sub>, |u<sub>R</sub>| + c<sub>R</sub>), the Rusanov speed of [FS] Sec. 4.1, p. 163.
More dissipative than HLLC.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[LV]</td>
    <td valign=\"top\">R.J. LeVeque, <em>Finite Volume Methods for Hyperbolic Problems</em>, Cambridge University Press, 2002. <a href=\"https://doi.org/10.1017/CBO9780511791253\">doi:10.1017/CBO9780511791253</a></td></tr>
<tr><td valign=\"top\">[FS]</td>
    <td valign=\"top\">D. Furfaro, R. Saurel, <em>A simple HLLC-type Riemann solver for compressible non-equilibrium two-phase flows</em>, Computers &amp; Fluids 111 (2015) 159-178. <a href=\"https://doi.org/10.1016/j.compfluid.2015.01.016\">doi:10.1016/j.compfluid.2015.01.016</a></td></tr>
</table>
</html>"));
        end LLF_Flux;

        function HLLC_Flux
          "HLLC flux of the Euler equations (Davis wave speeds)"
          extends PartialNumFlux;
        protected
          Real SL, SR, Sstar;
          Real qL, qR "rho_K*(S_K - u_K)";
          Real rhoLs, rhoRs "Star-region densities";
          Real ELs, ERs "Star-region specific total energies";
        algorithm
          SL := min(uL_in - cL_in, uR_in - cR_in);
          SR := max(uL_in + cL_in, uR_in + cR_in);
          qL := rhoL_in*(SL - uL_in);
          qR := rhoR_in*(SR - uR_in);
          // Contact wave speed
          Sstar := (pR_in - pL_in + qL*uL_in - qR*uR_in)/(qL - qR);
          if SL >= 0 then
            F_rho_out := rhoL_in*uL_in;
            F_rhou_out := rhoL_in*uL_in^2 + pL_in;
            F_rhoE_out := uL_in*(rhoL_in*EL_in + pL_in);
          elseif Sstar >= 0 then
            rhoLs := qL/(SL - Sstar);
            ELs := EL_in + (Sstar - uL_in)*(Sstar + pL_in/qL);
            F_rho_out := rhoL_in*uL_in + SL*(rhoLs - rhoL_in);
            F_rhou_out := rhoL_in*uL_in^2 + pL_in + SL*(rhoLs*Sstar - rhoL_in*uL_in);
            F_rhoE_out := uL_in*(rhoL_in*EL_in + pL_in) + SL*(rhoLs*ELs - rhoL_in*EL_in);
          elseif SR > 0 then
            rhoRs := qR/(SR - Sstar);
            ERs := ER_in + (Sstar - uR_in)*(Sstar + pR_in/qR);
            F_rho_out := rhoR_in*uR_in + SR*(rhoRs - rhoR_in);
            F_rhou_out := rhoR_in*uR_in^2 + pR_in + SR*(rhoRs*Sstar - rhoR_in*uR_in);
            F_rhoE_out := uR_in*(rhoR_in*ER_in + pR_in) + SR*(rhoRs*ERs - rhoR_in*ER_in);
          else
            F_rho_out := rhoR_in*uR_in;
            F_rhou_out := rhoR_in*uR_in^2 + pR_in;
            F_rhoE_out := uR_in*(rhoR_in*ER_in + pR_in);
          end if;
          annotation (Documentation(info="<html>
<p>HLLC flux [TSS], [T] with the Davis wave-speed estimates [D] S<sub>L</sub> = min(u<sub>L</sub> - c<sub>L</sub>,
u<sub>R</sub> - c<sub>R</sub>), S<sub>R</sub> = max(u<sub>L</sub> + c<sub>L</sub>, u<sub>R</sub> + c<sub>R</sub>) and the
contact speed S<sub>*</sub> from the HLL momentum balance. The formulas are those of [FS] Sec. 4, pp. 163-164, for a
single phase (alpha<sub>L</sub> = alpha<sub>R</sub>, no interfacial pressure P<sub>I</sub>): Davis speeds Sec. 4.1;
S<sub>*</sub> = S<sub>M</sub> of Eq. (6); star states rho*, E* of Eq. (10) (left) and Eq. (13) (right); star fluxes
F* = F<sub>K</sub> + S<sub>K</sub> (U*<sub>K</sub> - U<sub>K</sub>) from the Rankine-Hugoniot relations Eq. (7). With
q<sub>K</sub> = rho<sub>K</sub> (S<sub>K</sub> - u<sub>K</sub>) they read S<sub>*</sub> = (p<sub>R</sub> - p<sub>L</sub> +
q<sub>L</sub> u<sub>L</sub> - q<sub>R</sub> u<sub>R</sub>)/(q<sub>L</sub> - q<sub>R</sub>), rho*<sub>K</sub> =
q<sub>K</sub>/(S<sub>K</sub> - S<sub>*</sub>), E*<sub>K</sub> = E<sub>K</sub> + (S<sub>*</sub> - u<sub>K</sub>)(S<sub>*</sub> +
p<sub>K</sub>/q<sub>K</sub>), as coded. The 3-equation system has a contact wave, which HLLC resolves (HLL [HLL] would
smear it). It is the flux of [H] (with second-order slope reconstruction) and the default of
the 3-equation core.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[FS]</td>
    <td valign=\"top\">D. Furfaro, R. Saurel, <em>A simple HLLC-type Riemann solver for compressible non-equilibrium two-phase flows</em>, Computers &amp; Fluids 111 (2015) 159-178. <a href=\"https://doi.org/10.1016/j.compfluid.2015.01.016\">doi:10.1016/j.compfluid.2015.01.016</a></td></tr>
<tr><td valign=\"top\">[TSS]</td>
    <td valign=\"top\">E.F. Toro, M. Spruce, W. Speares, <em>Restoration of the contact surface in the HLL-Riemann solver</em>, Shock Waves 4 (1994) 25-34.</td></tr>
<tr><td valign=\"top\">[T]</td>
    <td valign=\"top\">E.F. Toro, <em>Riemann Solvers and Numerical Methods for Fluid Dynamics: A Practical Introduction</em>, 3rd ed., Springer, Berlin, 2009.</td></tr>
<tr><td valign=\"top\">[D]</td>
    <td valign=\"top\">S.F. Davis, <em>Simplified second-order Godunov-type methods</em>, SIAM Journal on Scientific and Statistical Computing 9 (1988) 445.</td></tr>
<tr><td valign=\"top\">[HLL]</td>
    <td valign=\"top\">A. Harten, P.D. Lax, B. van Leer, <em>On upstream differencing and Godunov-type schemes for hyperbolic conservation laws</em>, SIAM Review 25(1) (1983) 35-61. <a href=\"https://doi.org/10.1137/1025002\">doi:10.1137/1025002</a></td></tr>
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
</table>
</html>"));
        end HLLC_Flux;
        annotation (Documentation(info="<html>
<p>Numerical fluxes of the one-dimensional Euler equations (mass, momentum, total energy) of the compressible
vapour core, with the frozen sound speed in the wave estimates.</p>
</html>"));
      end Euler3Eqs;
      annotation (Documentation(info="<html>
<p>Finite-volume numerics of the one-dimensional vapour cores: slope limiter, numerical fluxes of the
2-equation and 3-equation systems (<a href=\"modelica://ATHOS.Components.Numerics.Saturated2Eqs\">Saturated2Eqs</a>,
<a href=\"modelica://ATHOS.Components.Numerics.Euler3Eqs\">Euler3Eqs</a>), wall pressure of the moving wall, smooth ramp;
and the functions of the capillary limit with an anchored wet point and of the inactive length. All the functions are
event-free (relations inside functions generate no events).</p>
<h4>Sources of the vapour numerics</h4>
<p>[LV], [FS] and [B] are the references of the scheme; [H] gives the choices of the LCVF model. Pages are those of the
printed book [LV] and of the journal issues. \"ATHOS\" marks a choice of this library with no reference.</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Element</th><th>Where</th><th>Source</th></tr>
<tr><td>Semi-discrete finite volumes (method of lines), integrated by the simulation tool</td><td>vapour cores</td>
    <td>[LV] Sec. 10.4, Eq. (10.12), p. 192. [H] Sec. 3, p. 6 integrates with BDF-2; here DASSL (tool choice)</td></tr>
<tr><td>Cell update on a non-uniform mesh (cell width dx[j])</td><td>vapour cores</td>
    <td>[LV] Sec. 6.17, Eqs. (6.70)-(6.71), pp. 125-126</td></tr>
<tr><td>Piecewise-linear (MUSCL) reconstruction, cell-centre values</td><td>vapour cores</td>
    <td>[LV] Sec. 6.4, Eq. (6.11), p. 106; slope limiting Sec. 6.9, p. 111</td></tr>
<tr><td>van Albada limiter, slope form (differentiable)</td><td><a href=\"modelica://ATHOS.Components.Numerics.limitedSlope\">limitedSlope</a></td>
    <td>van Albada, van Leer, Roberts (1982), see limitedSlope; replaces the van Leer limiter of [LV] Eq. (6.39b), p. 115</td></tr>
<tr><td>One-sided slopes over the distance between cell centres</td><td>vapour cores</td>
    <td>[LV] Sec. 6.17.1, Eq. (6.75), p. 127</td></tr>
<tr><td>Reconstruction of the primitive variables, extrapolation by dx/2</td><td>vapour cores</td>
    <td>[FS] Appendix B, p. 175 (without the half-step predictor)</td></tr>
<tr><td>LLF (Rusanov) flux</td><td>Saturated2Eqs.LLF_Flux, Euler3Eqs.LLF_Flux</td>
    <td>[LV] Sec. 12.5, Eqs. (12.12)-(12.13), p. 233; speed max(|u| + c): [FS] Sec. 4.1, p. 163</td></tr>
<tr><td>Smooth LLF (startup faces)</td><td>Saturated2Eqs.LLF_FluxSmooth</td><td>ATHOS (modification of [LV] Eq. (12.12))</td></tr>
<tr><td>HLL flux</td><td>Saturated2Eqs.HLL_Flux</td>
    <td>[LV] Sec. 15.3.7, Eqs. (15.58)-(15.59), p. 328, with Eq. (15.10), p. 315 and Eq. (4.55), p. 84</td></tr>
<tr><td>Davis wave-speed estimates</td><td>HLL_Flux, HLLC_Flux</td><td>[FS] Sec. 4.1, p. 163 (original: [D])</td></tr>
<tr><td>HLLC flux</td><td>Euler3Eqs.HLLC_Flux</td>
    <td>[FS] Sec. 4, Eqs. (6), (7), (10), (13), pp. 163-164, single phase (original: [TSS], [T])</td></tr>
<tr><td>Saturated barotropic 2x2 system, wave speed c<sub>sat</sub></td><td>Saturated2Eqs, VaporCore2Eqs</td><td>ATHOS</td></tr>
<tr><td>Solid wall: mirror state and Riemann problem</td><td><a href=\"modelica://ATHOS.Components.Numerics.wallPressure\">wallPressure</a></td>
    <td>[B] Sec. 4.3, p. 3806; [LV] Sec. 7.3.3, Eq. (7.16), p. 137; closed form of p* derived in wallPressure</td></tr>
<tr><td>Variable section: face area min(A<sub>i-1</sub>, A<sub>i</sub>)</td><td>vapour cores (aL, aR)</td><td>[B] Sec. 2, p. 3800</td></tr>
<tr><td>Variable section: step wall pushed by the cell pressure, -p (A<sub>out</sub> - A<sub>in</sub>)</td><td>vapour cores</td><td>[B] Sec. 2, p. 3799</td></tr>
<tr><td>Face area as the mean of the two cells (<code>faceAreaMean</code>)</td><td>vapour cores</td><td>ATHOS</td></tr>
<tr><td>Moving wall: a face is a wall when either adjacent cell is below the threshold</td><td>vapour cores, startup</td>
    <td>[H] Sec. 2.2, p. 3 (threshold from the Knudsen number: ATHOS, mean free path of [CF])</td></tr>
<tr><td>Inactive length: open area of the face upstream of the front interpolated linearly</td><td>vapour cores, startup</td>
    <td>[H] Sec. 2.7, p. 6</td></tr>
<tr><td>Partially open face: mass and energy phi F, momentum phi F + (1 - phi) p*</td><td>vapour cores, startup</td>
    <td>ATHOS (same open/wall split of a face as the area step of [B] Sec. 2, pp. 3799-3800)</td></tr>
<tr><td>Slopes weighted by phi (first order next to a closed interior face)</td><td>vapour cores, startup</td><td>ATHOS</td></tr>
<tr><td>End caps: mirror ghost cell (same rho, p, T, E; opposite u) for the MUSCL slopes of the end cells</td><td>vapour cores</td>
    <td>[LV] Sec. 7.3.3, Eq. (7.16), p. 137</td></tr>
<tr><td>End caps without startup: zero mass flux, momentum flux = cell pressure</td><td>vapour cores</td><td>ATHOS</td></tr>
<tr><td>Positivity floors, relaxation of the cold cells, H<sub>cap</sub>, hysteresis/smooth switching, smooth
    interfacial momentum sink</td><td>vapour cores</td><td>ATHOS</td></tr>
</table>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[LV]</td>
    <td valign=\"top\">R.J. LeVeque, <em>Finite Volume Methods for Hyperbolic Problems</em>, Cambridge University Press, 2002. <a href=\"https://doi.org/10.1017/CBO9780511791253\">doi:10.1017/CBO9780511791253</a></td></tr>
<tr><td valign=\"top\">[FS]</td>
    <td valign=\"top\">D. Furfaro, R. Saurel, <em>A simple HLLC-type Riemann solver for compressible non-equilibrium two-phase flows</em>, Computers &amp; Fluids 111 (2015) 159-178. <a href=\"https://doi.org/10.1016/j.compfluid.2015.01.016\">doi:10.1016/j.compfluid.2015.01.016</a></td></tr>
<tr><td valign=\"top\">[B]</td>
    <td valign=\"top\">R.A. Berry, R. Saurel, O. Le Metayer, <em>The Discrete Equation Method (DEM) for Fully Compressible, Two-Phase Flows in Ducts of Spatially Varying Cross-Section</em>, Nuclear Engineering and Design 240(11) (2010) 3797-3818. <a href=\"https://doi.org/10.1016/j.nucengdes.2010.08.003\">doi:10.1016/j.nucengdes.2010.08.003</a></td></tr>
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
<tr><td valign=\"top\">[CF]</td>
    <td valign=\"top\">Y. Cao, A. Faghri, <em>A numerical analysis of high-temperature heat pipe startup from the frozen state</em>, Journal of Heat Transfer 115(1) (1993) 247-254. <a href=\"https://doi.org/10.1115/1.2910657\">doi:10.1115/1.2910657</a></td></tr>
<tr><td valign=\"top\">[D]</td>
    <td valign=\"top\">S.F. Davis, <em>Simplified second-order Godunov-type methods</em>, SIAM Journal on Scientific and Statistical Computing 9 (1988) 445.</td></tr>
<tr><td valign=\"top\">[TSS]</td>
    <td valign=\"top\">E.F. Toro, M. Spruce, W. Speares, <em>Restoration of the contact surface in the HLL-Riemann solver</em>, Shock Waves 4 (1994) 25-34.</td></tr>
<tr><td valign=\"top\">[T]</td>
    <td valign=\"top\">E.F. Toro, <em>Riemann Solvers and Numerical Methods for Fluid Dynamics: A Practical Introduction</em>, 3rd ed., Springer, Berlin, 2009.</td></tr>
</table>
</html>"));
    end Numerics;

    package Parts
      "Reusable parts of the LCVF heat pipes: wall conduction and vapour cores"
      extends Modelica.Icons.Package;

      model WickConduction2D
        "2D axisymmetric conduction in wick, liquid annulus and cladding"
        extends ATHOS.Components.BaseClasses.PartialGeometry;

        import SI = Modelica.Units.SI;
        import Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_a;
        import Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_b;

        replaceable package Medium = ATHOS.Media.Sodium               "Working fluid"
          annotation (choicesAllMatching=true);

        parameter Integer n_HP = 1 "Number of parallel heat pipes (the ports carry the total heat)";
        parameter SI.Temperature Top(displayUnit="K") = 800 "Initial temperature (transient init) and nominal scale";

        parameter ATHOS.Wicks.WickGeometry wick(
          R_i=Rwick_i,
          R_wick_o=Rwick_o,
          R_clad_i=Rclad_i)
          "Capillary structure (porosity enters k and rho*c of the wick layer)";
        parameter ATHOS.Wicks.ConductivityModel conductivityModel=ATHOS.Wicks.ConductivityModel.Parallel
          "Closure for the effective conductivity of the capillary layer";

        // --- Zoned radial mesh: faces aligned with the material interfaces ---
        parameter Integer nR_wick = 2 "Radial cells in the wick (Rwick_i .. Rwick_o)";
        parameter Integer nR_gap = 2 "Radial cells in the liquid annulus (Rwick_o .. Rclad_i); set 0 if no gap";
        parameter Integer nR_clad = 0 "Radial cells in the cladding (Rclad_i .. Rclad_o); set 0 if Dclad_o = Dclad_i";
        final parameter Integer nR = nR_wick + nR_gap + nR_clad "Total number of radial cells";

        parameter SI.ThermalConductivity kclad = 100;
        parameter SI.SpecificHeatCapacity cclad = 500;
        parameter SI.Density rhoclad = 1000;
        parameter SI.ThermalConductivity kwick = 100;
        parameter SI.SpecificHeatCapacity cwick = 500;
        parameter SI.Density rhowick = 1000;
        parameter Boolean useCladMaterial = false
          "true: cladding k, cp, rho from CladMaterial(T2D); false: constants kclad, cclad, rhoclad" annotation (Evaluate=true);
        replaceable package CladMaterial = ATHOS.Media.Solids.TZM
          constrainedby ATHOS.Media.Solids.PartialSolidMaterial               "Cladding material (used if useCladMaterial)";
        parameter Boolean useWickMaterial = false
          "true: k, cp, rho of the wick solid from WickMaterial(T2D); false: constants kwick, cwick, rhowick" annotation (Evaluate=true);
        replaceable package WickMaterial = ATHOS.Media.Solids.TZM
          constrainedby ATHOS.Media.Solids.PartialSolidMaterial               "Wick solid material (used if useWickMaterial)";

        // ------------------------------------------------------------------
        // --- Radial energy distribution in the wick ([H] Sec. 2.4-2.5) ---
        // ------------------------------------------------------------------
        // The enthalpy carried by the liquid, Gamma*A'*E_l, is added uniformly over the wick + annulus
        // volume (q_vol, [H] Eq. 23) and removed at the interface (phi_r_in[1]). The interface condition
        // acts on the wick SURFACE temperature, as in [H], where the liquid conduction is solved with
        // first-order finite elements and has nodes on the surface: InterfacePort.T = T_surf follows from
        // the continuity of the flux across the half cell between the centre of cell 1 and the surface,
        //   G_half*(T_surf - T2D[1]) = q_int_l*A',   G_half = 2 pi k2D[1]/ln(r_c/R_i)  (exact cylindrical half cell,
        //   r_c = centre of cell 1, R_i = wick inner surface; the same form as G_o at the outer surface).
        parameter Real eps_Edot(unit="W") = 1e-3 "Regularization of the advection normalization";

        parameter Boolean SteadyState_init = true "true: der(T2D) = 0 at t = 0; false: T2D = T_start";
        parameter SI.Temperature T_start(displayUnit="K") = Top "Initial temperature (transient initialization)";

        final parameter SI.Length t_wick = Rwick_o - Rwick_i;
        final parameter SI.Length t_gap = Rclad_i - Rwick_o;
        final parameter SI.Length t_clad = Rclad_o - Rclad_i;
        final parameter SI.Radius dr_wick = t_wick/max(nR_wick, 1);
        final parameter SI.Radius dr_gap = t_gap/max(nR_gap, 1);
        final parameter SI.Radius dr_clad = t_clad/max(nR_clad, 1);
        final parameter SI.Radius r_interface[nR + 1] = {if i <= nR_wick then Rwick_i + (i - 1)*dr_wick
                                                         elseif i <= nR_wick + nR_gap then Rwick_o + (i - 1 - nR_wick)*dr_gap
                                                         else Rclad_i + (i - 1 - nR_wick - nR_gap)*dr_clad for i in 1:nR + 1};
        final parameter SI.Radius dr_r[nR] = {r_interface[i + 1] - r_interface[i] for i in 1:nR} "Radial cell widths";
        final parameter SI.Radius r[nR] = {(r_interface[i] + r_interface[i + 1])/2 for i in 1:nR} "Radial cell centers";
        final parameter SI.Length dist_r[nR + 1] = cat(1, {dr_r[1]/2}, {(dr_r[i - 1] + dr_r[i])/2 for i in 2:nR}, {dr_r[nR]/2})
          "Distance between adjacent radial cell centers";
        // Per-cell radial mesh: same zoning and the same arithmetic as r_interface, with the local radii. For a
        // uniform section rx_interface[:, j] = r_interface (r_interface, dr_r, r, dist_r are kept as the reference mesh).
        final parameter SI.Radius rx_interface[nR + 1, n] = {{if i <= nR_wick then Rwick_i_x[j] + (i - 1)*((Rwick_o_x[j] - Rwick_i_x[j])/max(nR_wick, 1))
                                                             elseif i <= nR_wick + nR_gap then Rwick_o_x[j] + (i - 1 - nR_wick)*((Rclad_i_x[j] - Rwick_o_x[j])/max(nR_gap, 1))
                                                             else Rclad_i_x[j] + (i - 1 - nR_wick - nR_gap)*((Rclad_o_x[j] - Rclad_i_x[j])/max(nR_clad, 1)) for j in 1:n} for i in 1:nR + 1}
          "Per-cell radial faces";
        final parameter SI.Radius drx[nR, n] = {{rx_interface[i + 1, j] - rx_interface[i, j] for j in 1:n} for i in 1:nR} "Per-cell radial widths";
        final parameter SI.Length distx_r[nR + 1, n] = {{if i == 1 then drx[1, j]/2 elseif i == nR + 1 then drx[nR, j]/2
                                                         else (drx[i - 1, j] + drx[i, j])/2 for j in 1:n} for i in 1:nR + 1}
          "Per-cell distance between radial centres";
        final parameter SI.Area A_ax[nR, n] = {{pi*(rx_interface[i + 1, j]^2 - rx_interface[i, j]^2) for j in 1:n} for i in 1:nR}
          "Annular area of each FV cell (axial conduction)";
        final parameter SI.Volume V2D[nR, n] = {{pi*(rx_interface[i + 1, j]^2 - rx_interface[i, j]^2)*dx[j] for j in 1:n} for i in 1:nR}
          "FV-cell volumes";

        // --- Liquid properties ---
        SI.Temperature T2D[nR, n](each start=T_start, each nominal=Top, each displayUnit="K") "2D liquid/wick/cladding temperature";
        SI.ThermalConductivity k2D[nR, n] "Cell thermal conductivity";
        Real rho2Dc2D[nR, n](each unit="J/(m3.K)") "Cell volumetric heat capacity rho*cp";
        SI.ThermalConductivity k_r_face[nR + 1, n] "Radial face conductivity (series/harmonic combination of the two half-cells)";
        SI.ThermalConductivity k_z_face[nR, n + 1] "Axial face conductivity (distance-weighted arithmetic mean)";

        // --- Liquid energy advection model ([H] Eqs. 23-27) ---
        Real q_vol[nR, n](each unit="W/m3");
        Real E_dot_plus(unit="W") "Integral positive power";
        Real E_dot_minus(unit="W") "Integral negative power";
        Real f_norm "Normalization factor";

        // --- Fluxes and sources (outflows of each cell) ---
        Real phi_r_in[nR, n](each unit="W");
        Real phi_z_in[nR, n](each unit="W");
        Real phi_r_out[nR, n](each unit="W");
        Real phi_z_out[nR, n](each unit="W");
        Real QT2D[nR, n](each unit="W");

        // --- Interface with the vapour core ---
        SI.Temperature T_surf[n](each start=Top, each nominal=Top, each displayUnit="K")
          "Liquid temperature at the wick inner surface (= InterfacePort.T)";
        Real G_half[n](each unit="W/(m.K)")
          "Conductance per unit length, centre of cell 1 -> wick surface (exact cylindrical half cell)";
        HeatPort_a InterfacePort[n]
          "Wick inner surface, one element per axial cell: T = surface liquid temperature,
     Q_flow = conductive heat from the liquid-vapour interface INTO the wall"
          annotation (Placement(transformation(extent={{-10,90},{10,110}})));
        Modelica.Blocks.Interfaces.RealInput q_prime_adv[n](each unit="W/m")
          "Advective power per unit length carried by the liquid across the interface, -Gamma_int*A'*E_l"
          annotation (Placement(transformation(extent={{-20,-20},{20,20}}, rotation=270, origin={60,120})));

        // --- External BCs ---
        HeatPort_a EvaporatorPort[n_ev] "Outer surface along the evaporator"
          annotation (Placement(transformation(extent={{-110,30},{-90,50}})));
        HeatPort_a AdiabaticPort[n_ad] "Outer surface along the adiabatic section (unconnected = adiabatic)"
          annotation (Placement(transformation(extent={{-110,-10},{-90,10}})));
        HeatPort_b CondenserPort[n_con] "Outer surface along the condenser"
          annotation (Placement(transformation(extent={{90,-10},{110,10}})));
        Real Q_ext[n](each unit="W/m") "External linear heat rate (per heat pipe)";
        SI.Temperature T_o[n](each start=T_start, each nominal=Top, each displayUnit="K")
          "Outer surface temperature (= temperature of the external ports)";
        Real G_o[n](each unit="W/(m.K)")
          "Conductance per unit length, centre of the outer cell -> outer surface (exact cylindrical half cell)";

        // --- Heat through the evaporator and condenser walls ---
        Real Q_flow_in(unit="W")
          "Heat through the evaporator ports, all n_HP pipes (sum of EvaporatorPort.Q_flow: positive into the heat pipe)";
        Real Q_flow_out(unit="W")
          "Heat through the condenser ports, all n_HP pipes (sum of CondenserPort.Q_flow: negative when heat is rejected)";

      initial equation

        if SteadyState_init then
          for j in 1:n loop
            for i in 1:nR loop
              der(T2D[i, j]) = 0;
            end for;
          end for;
        else
          for j in 1:n loop
            for i in 1:nR loop
              T2D[i, j] = T_start;
            end for;
          end for;
        end if;

      equation

        // --- Geometry consistency checks ---
        assert(t_wick > 0, "WickConduction2D: wick thickness must be positive (Dwick_o > Dwick_i)");
        assert(t_gap > -1e-12, "WickConduction2D: Rclad_i must be >= Rwick_o");
        assert(t_clad > -1e-12, "WickConduction2D: Rclad_o must be >= Rclad_i");
        assert(nR_wick >= 1, "WickConduction2D: nR_wick must be >= 1");
        assert((t_gap > 1e-9) == (nR_gap > 0), "WickConduction2D: nR_gap must be > 0 if and only if an annular gap exists (Rclad_i > Rwick_o)");
        assert((t_clad > 1e-9) == (nR_clad > 0), "WickConduction2D: nR_clad must be > 0 if and only if the cladding has finite thickness (Dclad_o > Dclad_i)");
        assert(n >= 3, "WickConduction2D: at least 3 axial cells are required");
        for j in 1:n loop
          assert(Rwick_o_x[j] > Rwick_i_x[j] and Rclad_i_x[j] >= Rwick_o_x[j] - 1e-12 and Rclad_o_x[j] >= Rclad_i_x[j] - 1e-12,
            "WickConduction2D: per-cell radii must satisfy Rwick_i < Rwick_o <= Rclad_i <= Rclad_o");
          assert((Rclad_i_x[j] - Rwick_o_x[j] > 1e-9) == (nR_gap > 0) and (Rclad_o_x[j] - Rclad_i_x[j] > 1e-9) == (nR_clad > 0),
            "WickConduction2D: the gap/cladding layers must exist (or not) in every cell, consistently with nR_gap/nR_clad");
        end for;

        // --- External ports: OUTER SURFACE ---
        // The ports carry the surface temperature T_o, linked to the centre of the outer cell by the exact
        // cylindrical resistance of the half cell, as in Auxiliary.HollowCylinderBase:
        //   Q_ext = G_o*(T_o - T2D[nR]),  G_o = 2 pi k2D[nR]/ln(R_o/r_c)   (per unit length, per heat pipe).
        // The energy balance of the cell is unchanged (phi_r_out[nR] = -Q_ext*dx); only the port temperature
        // moves from the cell centre to the surface. One linear equation per axial cell, no new state.
        for j in 1:n loop
          G_o[j] = 2*pi*k2D[nR, j]/log(rx_interface[nR + 1, j]/((rx_interface[nR, j] + rx_interface[nR + 1, j])/2));
          Q_ext[j] = G_o[j]*(T_o[j] - T2D[nR, j]);
        end for;
        for j in 1:n_ev loop
          EvaporatorPort[j].T = T_o[j];
          Q_ext[j] = (EvaporatorPort[j].Q_flow/n_HP)/dx[j];
        end for;
        for j in (n_ev + 1):(n_ev + n_ad) loop
          AdiabaticPort[j - n_ev].T = T_o[j];
          Q_ext[j] = (AdiabaticPort[j - n_ev].Q_flow/n_HP)/dx[j];
        end for;
        for j in (n_ev + n_ad + 1):n loop
          CondenserPort[j - n_ev - n_ad].T = T_o[j];
          Q_ext[j] = (CondenserPort[j - n_ev - n_ad].Q_flow/n_HP)/dx[j];
        end for;

        // --- Interface with the vapour core ---
        for j in 1:n loop
          T_surf[j] = InterfacePort[j].T;
          G_half[j] = 2*pi*k2D[1, j]/log(((rx_interface[1, j] + rx_interface[2, j])/2)/rx_interface[1, j]);
          // Flux continuity across the half cell. Together with q_int_l = H*(T - T_surf) in the vapour
          // core it gives one scalar equation in T_surf per cell; with H -> 0 (dry-out) T_surf -> T2D[1, j].
          InterfacePort[j].Q_flow = G_half[j]*dx[j]*(T_surf[j] - T2D[1, j]);
        end for;

        // --- Liquid energy advection source ([H] Eqs. 23-27) ---
        // NOTE ON noEvent - A PERFORMANCE FIX, NOT A COSMETIC ONE. max(0,x) and min(0,x) are
        // relations on a continuous variable, so without noEvent each generates a crossing function
        // PER CELL, and q_prime_adv is ~0 through the whole adiabatic section, so a large fraction
        // of them sit permanently ON their threshold and chatter. noEvent is SAFE here: max(0,x) and
        // min(0,x) are continuous, and the discontinuous selection in q_vol multiplies q_prime_adv
        // itself, which is zero exactly where the branch switches.
        E_dot_plus = sum(noEvent(max(0, q_prime_adv[j]))*dx[j] for j in 1:n);
        E_dot_minus = sum(noEvent(min(0, q_prime_adv[j]))*dx[j] for j in 1:n);
        f_norm = -E_dot_minus/(E_dot_plus + eps_Edot);

        for j in 1:n loop
          for i in 1:nR loop
            if i <= nR_wick + nR_gap then
              // Distributed uniformly over wick + annulus (zone index), zero in the cladding
              q_vol[i, j] = -(q_prime_adv[j]/A_wickRegion_x[j])*(if noEvent(q_prime_adv[j] > 0) then f_norm else 1.0);
            else
              q_vol[i, j] = 0;
            end if;
          end for;
        end for;

        // --- Thermal properties by zone index (faces are aligned with material interfaces) ---
        for j in 1:n loop
          for i in 1:nR loop
            if i <= nR_wick then
              k2D[i, j] = ATHOS.Wicks.wickConductivity(
                      wick,
                      Medium.LiquidThermalConductivity_fun(T2D[i, j]),
                      (if useWickMaterial then WickMaterial.thermalConductivity(
                  T2D[i, j]) else kwick),
                      conductivityModel);
              rho2Dc2D[i, j] = wick.porosity*Medium.LiquidDensity_fun(T2D[i, j])*Medium.LiquidHeatCapacity_fun(T2D[i, j])
                             + (1 - wick.porosity)*(if useWickMaterial then
                                 WickMaterial.density(T2D[i, j])*WickMaterial.specificHeatCapacity(T2D[i, j]) else rhowick*cwick);
            elseif i <= nR_wick + nR_gap then
              // Liquid annulus (gap)
              k2D[i, j] = Medium.LiquidThermalConductivity_fun(T2D[i, j]);
              rho2Dc2D[i, j] = Medium.LiquidDensity_fun(T2D[i, j])*Medium.LiquidHeatCapacity_fun(T2D[i, j]);
            else
              // Cladding
              k2D[i, j] = if useCladMaterial then CladMaterial.thermalConductivity(T2D[i, j]) else kclad;
              rho2Dc2D[i, j] = if useCladMaterial then
                                 CladMaterial.density(T2D[i, j])*CladMaterial.specificHeatCapacity(T2D[i, j]) else rhoclad*cclad;
            end if;
          end for;
        end for;

        // --- Face conductivities ---
        // Radial: series combination of the two half-cells (exact for layered media,
        // reduces to the harmonic mean for equal dr). Correct across material interfaces.
        for j in 1:n loop
          k_r_face[1, j] = k2D[1, j];
          for i in 2:nR loop
            k_r_face[i, j] = (drx[i - 1, j] + drx[i, j])/(drx[i - 1, j]/k2D[i - 1, j] + drx[i, j]/k2D[i, j]);
          end for;
          k_r_face[nR + 1, j] = k2D[nR, j];
        end for;
        // Axial: same material along x, distance-weighted arithmetic mean (linear interpolation to the face)
        for i in 1:nR loop
          k_z_face[i, 1] = k2D[i, 1];
          for j in 2:n loop
            k_z_face[i, j] = (k2D[i, j - 1]*dx[j] + k2D[i, j]*dx[j - 1])/(dx[j - 1] + dx[j]);
          end for;
          k_z_face[i, n + 1] = k2D[i, n];
        end for;

        // --- Volumetric heat in each cell ---
        for j in 1:n loop
          for i in 1:nR loop
            QT2D[i, j] = q_vol[i, j]*V2D[i, j];
          end for;
        end for;

        // --- Conduction fluxes ---
        for j in 1:n loop
          for i in 1:nR loop

            if i == 1 then
              // Interfacial boundary condition at the wick inner surface ([H] Eq. 21):
              //   phi_r_in[1] = (Gamma_int*E_l - q_int_l)*A'*dx = -q_prime_adv*dx - InterfacePort.Q_flow
              // NOTE ON THE SIGN OF q_int_l: Eq. 21 as printed carries -q_int_l; only +q_int_l
              // closes the interface energy balance with the outward face normal used here.
              phi_r_in[i, j] = -q_prime_adv[j]*dx[j] - InterfacePort[j].Q_flow;
            else
              phi_r_in[i, j] = 2*pi*rx_interface[i, j]*dx[j]*k_r_face[i, j]*((T2D[i, j] - T2D[i - 1, j])/distx_r[i, j]);
            end if;

            if i < nR then
              phi_r_out[i, j] = -2*pi*rx_interface[i + 1, j]*dx[j]*k_r_face[i + 1, j]*((T2D[i + 1, j] - T2D[i, j])/distx_r[i + 1, j]);
            else
              phi_r_out[nR, j] = -Q_ext[j]*dx[j];
            end if;

            if j == 1 then
              phi_z_in[i, j] = 0;
            else
              // face area: mean of the two annular areas (= the area itself for a uniform section)
              phi_z_in[i, j] = 0.5*(A_ax[i, j - 1] + A_ax[i, j])*k_z_face[i, j]*((T2D[i, j] - T2D[i, j - 1])/dist_x[j]);
            end if;

            if j < n then
              phi_z_out[i, j] = -0.5*(A_ax[i, j] + A_ax[i, j + 1])*k_z_face[i, j + 1]*((T2D[i, j + 1] - T2D[i, j])/dist_x[j + 1]);
            else
              phi_z_out[i, j] = 0;
            end if;

          end for;
        end for;

        // --- Energy balance ---
        for j in 1:n loop
          for i in 1:nR loop
            rho2Dc2D[i, j]*der(T2D[i, j])*V2D[i, j] = QT2D[i, j] - (phi_r_out[i, j] + phi_r_in[i, j] + phi_z_out[i, j] + phi_z_in[i, j]);
          end for;
        end for;

        // Heat inserted at the evaporator and extracted at the condenser (should balance at steady state)
        Q_flow_in = sum(EvaporatorPort.Q_flow);
        Q_flow_out = sum(CondenserPort.Q_flow);

        annotation (
          Icon(graphics={
              Rectangle(extent={{-100,60},{100,-60}}, lineColor={0,0,0}, fillColor={255,170,85}, fillPattern=FillPattern.Solid),
              Rectangle(extent={{-100,60},{100,30}}, lineColor={0,0,0}, fillColor={170,213,255}, fillPattern=FillPattern.Solid),
              Text(extent={{-90,20},{90,-20}}, textString="2D wick/wall"),
              Text(extent={{-150,-70},{150,-100}}, textString="%name", textColor={0,0,255})}),
          Documentation(info="<html>
<p>Two-dimensional axisymmetric heat conduction in wick, liquid annulus and cladding
  ([H] Sec. 2.3), finite volumes on a zoned radial mesh with faces aligned to
  <code>Rwick_o</code> and <code>Rclad_i</code>; series radial face conductivity, distance-weighted
  axial face conductivity. The liquid flow is represented only by the advection source of
  Eqs. 23-27, normalised so that it carries no net energy.</p>
  <h4>Coupling</h4>
  <ul>
    <li><code>InterfacePort[j]</code>: temperature of the wick inner surface and conductive heat
    flow q_int_l*A'*dx from the liquid-vapour interface into the wall;</li>
    <li><code>q_prime_adv[j]</code>: -Gamma_int*A'*E_l in W/m, from the vapour core;</li>
    <li><code>EvaporatorPort</code>, <code>AdiabaticPort</code>, <code>CondenserPort</code>: outer
    surface, total heat of <code>n_HP</code> pipes. The port temperature is the SURFACE temperature
    <code>T_o</code>, linked to the centre of the outer cell by the exact cylindrical half-cell conductance
    G_o = 2 pi k2D[nR]/ln(R_o/r_c),
    so the ports can be connected directly to the surface ports of <code>Auxiliary.HollowCylinderBase</code>
    and to radiative or convective links.</li>
  </ul>
  <h4>Per-cell section</h4>
  <p>The radial mesh is built per cell from <code>Rwick_i_x</code>, <code>Rwick_o_x</code>, <code>Rclad_i_x</code>,
  <code>Rclad_o_x</code> (same zoning in every cell). Axial conduction between two cells uses the mean of their annular
  areas for each layer; the end faces of a step (the annular discs where the radius changes) are not modelled, so large
  steps are only approximate. A uniform section reproduces the original equations exactly.</p>
  <h4>Interface with the vapour</h4>
  <p>As in [H]: the advective source of the liquid is distributed uniformly over wick and annulus
  ([H] Eq. 23) and the interface condition acts on the temperature of the wick surface, <code>T_surf</code>, which
  [H] obtains from the surface nodes of its finite-element discretization of the liquid conduction. Here
  <code>T_surf</code> follows from the continuity of the flux across the half cell between the centre of the first
  radial cell and the surface, with the exact cylindrical conductance G_half = 2 pi k2D[1]/ln(r_c/R_i), the same form as
  the outer half cell.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
</table>
</html>"));
      end WickConduction2D;

      model VaporCore2Eqs
        "Saturated 1D vapour core (mass, momentum), optional frozen startup"
        extends ATHOS.Components.BaseClasses.PartialGeometry;

        import SI = Modelica.Units.SI;
        import Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_b;

        replaceable package Medium = ATHOS.Media.Sodium               "Working fluid"
          annotation (choicesAllMatching=true);

        constant Real Ru = Modelica.Constants.R;
        constant Real k_B(unit="J/K") = 1.380649e-23 "Boltzmann constant (SI 2019, exact)";
        parameter SI.Temperature Top(displayUnit="K") = 800 "Guess operating temperature (start, nominal, transient init)";
        parameter SI.Acceleration g_x = 0 "Gravitational acceleration in axial direction";
        parameter ATHOS.Wicks.WickGeometry wick(
          R_i=Rwick_i,
          R_wick_o=Rwick_o,
          R_clad_i=Rclad_i) "Capillary structure (A_int_prime is used here)";
        final parameter ATHOS.Wicks.WickGeometry wick_x[n](
          each wickType=wick.wickType,
          each t_screen=wick.t_screen,
          each meshNumber=wick.meshNumber,
          each porosity_screen=wick.porosity_screen,
          each phi_screen=wick.phi_screen,
          each poreRadiusDefinition=wick.poreRadiusDefinition,
          each r_eff_user=wick.r_eff_user,
          each K_screen=wick.K_screen,
          each d_wire=wick.d_wire,
          each N_g=wick.N_g,
          each t_land=wick.t_land,
          each D_groove=wick.D_groove,
          each grooveFriction=wick.grooveFriction,
          each groovePitchRadius=wick.groovePitchRadius,
          R_i=Rwick_i_x,
          R_wick_o=Rwick_o_x,
          R_clad_i=Rclad_i_x)
          "Per-cell copy of the wick record (local radii); identical to wick for a uniform section";

        // --- Startup switch ---
        parameter Boolean startup = false
          "true: frozen-startup logic (Knudsen moving wall, T_floor, relaxation of the cold cells, Riemann end walls,
     inactive length). false: plain saturated core; every startup term is removed and the equations are those of the
     core without startup"
          annotation (Evaluate=true, Dialog(group="Startup (Knudsen)"));

        // --- Interfacial momentum transfer ---
        parameter Boolean interfacialMomentum = false
          "true: the vapour that condenses carries its axial momentum out of the vapour phase,
     S_mom = min(0, Gamma_s)*A'_int/Av*u (Gamma_s: condensation rate from the mass-flux divergence, smooth min).
     false (DEFAULT, as Sockeye): no interfacial momentum source, and
     the condenser gives back nearly the whole inertial pressure drop.";
        final parameter Real Gamma_eps(unit="kg/(m2.s)") = 1e-5
          "Width of the smooth min(0, Gamma) of the interfacial momentum sink, 0.5*(Gamma - sqrt(Gamma^2 + Gamma_eps^2))
     (always <= 0, error <= Gamma_eps/2 at Gamma = 0): the exact min has a kink where Gamma changes sign, which forces
     very small integration steps at high power";
        parameter Boolean frictionOn = true "Enable friction in vapor phase";
        parameter Boolean secondOrder = true "true: MUSCL 2nd-order reconstruction; false: 1st-order (Godunov)";
        parameter SI.Velocity u_nom = 100 "Velocity scale used for nominal attributes";

        parameter Boolean SteadyState_init = true
          "true: der(rho) = 0 and der(rhou) = 0 at t = 0; false: T = T_start (max(T_start, T_floor) with startup), rhou = 0";
        parameter SI.Temperature T_start(displayUnit="K") = Top "Initial temperature (transient initialization)";

        replaceable function numFlux = ATHOS.Components.Numerics.Saturated2Eqs.HLL_Flux
          constrainedby ATHOS.Components.Numerics.Saturated2Eqs.PartialNumFlux
          "Numerical flux for the 1D vapor equations (startup = false). Default HLL, the two-wave solver of the 2x2 system
     (HLLC without the contact wave, which this system does not have); LLF_Flux is more dissipative"
          annotation (choicesAllMatching=true);
        function numFluxStartup = ATHOS.Components.Numerics.Saturated2Eqs.LLF_FluxSmooth
          "Numerical flux at the OPEN faces with startup = true: LLF with smooth wave speeds. At a face that has just opened
     the velocities are at noise level and change sign, a kink of the standard LLF (and HLL) each time";

        // --- Startup: Knudsen regime and moving wall (used only with startup = true) ---
        parameter SI.Length sigma_coll(min=0) = 3.567e-10
          "Collision diameter of the working-fluid molecule. Default: sodium ([Sv]); set it for
     another fluid"
          annotation (Dialog(group="Startup (Knudsen)", enable=startup));
        parameter Real Kn_coeff = 1.051
          "Coefficient of the mean free path, lambda = Kn_coeff*k_B*T/(sqrt(2)*pi*sigma^2*p) ([CF])"
          annotation (Dialog(group="Startup (Knudsen)", enable=startup));
        parameter Real Kn_th = 1 "Continuum threshold: wall wherever Kn >= Kn_th. Default 1: upper bound of the vapour transport (transition band treated as continuum); Kn_th = 0.01 (conventional continuum limit, [H], [F]) is the lower bound"
          annotation (Dialog(group="Startup (Knudsen)", enable=startup));
        parameter Real r_Kn(min=1.0001) = 1.5 "Transition band: fully continuum for Kn <= Kn_th/r_Kn"
          annotation (Dialog(group="Startup (Knudsen)", enable=startup));
        parameter ATHOS.Components.Types.WallSwitching wallSwitching=ATHOS.Components.Types.WallSwitching.Hysteresis
          "Hysteresis (DEFAULT, binary wall as [H]: opens at Kn_th/r_Kn, closes at Kn_th, one event per switch) or
     Smooth (C1 ramp of w in the band; event-free, very slow face openings)"
          annotation (Evaluate=true, Dialog(group="Startup (Knudsen)", enable=
                startup));
        final parameter SI.Time tau_relax = 1e-2
          "Relaxation time of a cell whose wick is below T_floor towards saturation at rest at max(l_T, T_floor)";
        parameter SI.Temperature T_floor(displayUnit="K") = 450
          "Lowest vapour temperature. Must stay well above Medium.Tm: below it rho_sat(T) is clamped, its
     derivative vanishes and the saturated system (T state) becomes singular"
          annotation (Dialog(group="Startup (Knudsen)", enable=startup));
        final parameter SI.TemperatureDifference dT_exchange = 30
          "Ramp, above T_floor, over which the exchange with the wick is switched on (w_ex)";
        final parameter SI.Time tau_exchange_closed = 1e-3
          "Behind closed walls the kinetic HTC is put in series with H_cap = C_lat*Av/(A'*tau), C_lat = h_lv*drho_sat/dT
     (latent capacity of the saturated vapour): a closed cell follows its wick with ~this time constant. Open cells
     (w = 1): pure kinetic HTC";
        final parameter SI.Velocity u_eps_wall = 1e-2
          "Smoothing of |u_n| in the mirror-state wall pressure. At a face that has just opened the velocities are at noise
     level and change sign; with the exact |u| each sign change is a kink";
        final parameter SI.Density rho_nominal = if startup then Medium.VaporDensity_fun(T_floor) else rho_nom
          "Density scale of the nominal attributes (startup: the cold cells at T_floor)";

        // --- Coupling ---
        input Real f_dry "Dry-out multiplier on the evaporator interfacial transfer (1 = wet, 0 = dry)";
        input SI.Length L_inactive
          "Inactive length at the condenser end (pool + fixed L_ncg, from the heat pipe; used with startup = true): the core
     is walled at x = Lhp - L_inactive, the face upstream of the front cell opened by the free fraction of that cell
     ([H] Sec. 2.7)";
        HeatPort_b InterfacePort[n]
          "Wick inner surface, one element per axial cell: T = l_T, Q_flow = -q_int_l*A'*dx"
          annotation (Placement(transformation(extent={{-10,-110},{10,-90}})));
        Modelica.Blocks.Interfaces.RealOutput q_prime_adv[n](each unit="W/m")
          "Advective power per unit length carried by the liquid across the interface, -Gamma_int*A'*E_l"
          annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=270, origin={60,-110})));

        // ----------------------------------------------
        // --- Scaling: start/nominal derived from Top ---
        // ----------------------------------------------
        final parameter SI.Pressure p_nom = Medium.SaturationPressure_fun(Top) "Pressure scale";
        final parameter SI.Density rho_nom = Medium.VaporDensity_fun(Top) "Vapor density scale";
        final parameter Real rhou_nom(unit="kg/(m2.s)") = rho_nom*u_nom "Momentum-density scale";
        final parameter SI.SpecificEnthalpy hlv_nom = Medium.VaporEnthalpy_fun(Top) - Medium.LiquidEnthalpy_fun(Top) "Latent heat scale";
        final parameter SI.Temperature T_v0 = if startup then max(T_start, T_floor) else T_start
          "Initial vapour temperature (transient init)";
        final parameter SI.Pressure p_floor = 1e-3*Medium.SaturationPressure_fun(T_floor) "Startup pressure floor (faces, Kn)";
        final parameter SI.Density rho_floor = 1e-3*Medium.VaporDensity_fun(T_floor) "Startup density floor (faces)";
        final parameter SI.Density rho_eps = if startup then 1e-3*rho_floor else 1e-9 "Guard of u = rho*u/(rho + rho_eps)";
        final parameter SI.Density rho_min = if startup then rho_floor else 1e-6*rho_nom "Floor of the face densities";
        final parameter SI.Pressure p_min = if startup then p_floor else 1e-6*p_nom "Floor of the face pressures";
        final parameter Real KnFactor_x[n](each unit="Pa") = {Kn_coeff*k_B/(sqrt(2)*pi*sigma_coll^2*Dwick_i_x[j]) for j in 1:n}
          "Per-cell Kn = KnFactor_x*T/p (local vapour-core diameter)";

        // --- Variables ---
        SI.Temperature T[n](each start=if startup then T_v0 else Top, each nominal=Top, each displayUnit="K", each stateSelect=StateSelect.prefer) "Vapor temperature";
        SI.Density rho[n](each start=rho_nominal, each nominal=rho_nominal, each displayUnit="kg/m3") "Vapor density";
        Real rhou[n](each unit="kg/(m2.s)", each start=0, each nominal=rho_nominal*u_nom) "Vapor momentum density rho*u";
        SI.Velocity u[n](each nominal=u_nom) "Vapor velocity";
        SI.Pressure p[n](each start=p_nom, each nominal=p_nom, each displayUnit="Pa") "Vapor pressure";
        SI.MassFlowRate m[n](each nominal=rho_nominal*u_nom*Av) "Vapor mass flow rate";

        // --- Interfacial mass transfer ---
        Real Gamma_int[n](each unit="kg/(m2.s)", each nominal=1e-2) "Interfacial mass flux (liquid -> vapor)";
        SI.SpecificEnthalpy h[n](each nominal=hlv_nom) "Vapor specific enthalpy";
        SI.Density rho_int[n] "Interfacial (liquid) density";
        Real S_mom[n](each unit="N/m3")
          "Interfacial momentum source. Zero wherever the liquid is evaporating (it enters the
     vapour with no axial velocity) and negative wherever it is condensing.";
        Real Gamma_s[n](each unit="kg/(m2.s)") "Quasi-steady condensation rate used by the momentum sink";

        // --- Startup variables (without startup: w = w_ex = w_x = 1, phi = 1 inside, f_pool = 0, L_open = Lhp) ---
        Real Kn[n] "Knudsen number (diagnostic without startup)";
        Real w[n] "Continuum activity from Knudsen: 1 = continuum, 0 = rarefied (cell closed by walls)";
        Real w_ex[n] "Interfacial-exchange activity from the wick temperature (0 = wick below T_floor)";
        Real w_x[n] "Weight of the interfacial exchange, 1 - (1 - w_ex)*(1 - w); relaxation weight 1 - w_x";
        Real phi[n + 1] "Face opening: 1 = open, 0 = wall (end caps always walls)";
        Boolean active[n] "Hysteresis state (startup with wallSwitching = Hysteresis only)";
        SI.Temperature T_eq[n] "Relaxation target, max(l_T, T_floor)";
        SI.Density rho_eq[n] "Saturated density at T_eq";
        Real regime[n] "Diagnostic: 0 = wick below the melting point, 1 = rarefied/transition, 2 = continuum";
        SI.Length L_continuum "Length of vapour core in the continuum regime, sum(w*dx)";
        Real f_pool[n] "Fraction of each cell inside the inactive length (pool): 0 = free, 1 = fully inactive";
        Real w_eff[n] "Weight of the open-cell (kinetic) exchange, w*(1 - f_pool); the rest goes through H_cap";
        Real w_c[n] "Cumulative continuum activity from the evaporator end cap, w[1]*...*w[j]";
        SI.Length L_open "Length of the contiguous continuum region from the evaporator end cap (Lhp without startup)";

        // --- Friction ---
        SI.DynamicViscosity mu[n] "Vapor dynamic viscosity";
        Real Re[n] "Axial vapor Reynolds number";
        Real w_turb[n] "Laminar-turbulent blending weight (0..1)";
        Real F_fric[n](each unit="N/m3") "Viscous force density";

        // --- Liquid-side interfacial variables ---
        SI.Temperature l_T[n](each start=if startup then T_start else Top, each nominal=Top, each displayUnit="K") "Liquid temperature at the wick inner surface";
        SI.Temperature T_lex[n] "Wick temperature seen by the exchange (startup: max(l_T, T_floor))";
        SI.SpecificEnthalpy h_l_int[n] "Liquid enthalpy at the interface";
        Real H_kin[n](each unit="W/(m2.K)", each nominal=1e4) "Kinetic-theory interfacial HTC ([H] Eq. 19) times w_x and f_dry";
        Real H_cap[n](each unit="W/(m2.K)") "Closed-cell exchange conductance (0 without startup or if tau_exchange_closed = 0)";
        Real H_transf_l_int[n](each unit="W/(m2.K)", each nominal=1e4) "Interfacial heat transfer coefficient used";
        Real q_int_l[n](each unit="W/m2") "Heat flux from interface to liquid";
        SI.SpecificEnergy E_l_int[n](each nominal=hlv_nom) "Liquid interfacial specific total energy";

        // ------------------------------------------
        // --- Numerical FV scheme (vapor, 1D) ------
        // ------------------------------------------
        final parameter Real ord = if secondOrder then 1.0 else 0.0;
        // Guards of the van Albada limiter (Numerics.limitedSlope): for |a|, |b| << eps the slope tends to (a + b)/2, no limiting.
        // rho, p, T (E): 1e-3 of the scale over Lhp (T: 0.75 K/m at 900 K and 1.2 m, ~4 mK over a 5 mm cell), so differences
        // between neighbouring cells of the order of the solver error do not switch the limiter (on a flat profile a smaller
        // guard makes the integration much slower). u: 1e-8.
        final parameter Real eps_srho(unit="kg/m4") = 1e-3*(if startup then rho_floor else rho_nom)/Lhp;
        final parameter Real eps_su(unit="1/s") = 1e-8*u_nom/Lhp;
        final parameter Real eps_sp(unit="Pa/m") = 1e-3*(if startup then p_floor else p_nom)/Lhp;
        final parameter Real eps_sT(unit="K/m") = 1e-3*Top/Lhp;

        Real s_rho[n](each unit="kg/m4") "Limited slope of rho";
        Real s_u[n](each unit="1/s") "Limited slope of u";
        Real s_p[n](each unit="Pa/m") "Limited slope of p";
        Real s_T[n](each unit="K/m") "Limited slope of T";
        SI.Density rhoL[n + 1](each nominal=rho_nom), rhoR[n + 1](each nominal=rho_nom);
        SI.Velocity uL[n + 1](each nominal=u_nom), uR[n + 1](each nominal=u_nom);
        SI.Pressure pL[n + 1](each nominal=p_nom), pR[n + 1](each nominal=p_nom);
        SI.Temperature TL[n + 1](each nominal=Top), TR[n + 1](each nominal=Top);
        SI.Velocity cL[n + 1], cR[n + 1] "Saturated-system characteristic speeds";
        Real Fo_rho[n + 1](each unit="kg/(m2.s)") "Open-face mass flux";
        Real Fo_rhou[n + 1](each unit="Pa") "Open-face momentum flux";
        SI.Pressure pw_L[n + 1] "Wall pressure seen by the cell LEFT of face f (mirror-state Riemann)";
        SI.Pressure pw_R[n + 1] "Wall pressure seen by the cell RIGHT of face f (mirror-state Riemann)";
        Real F_rho[n + 1](each unit="kg/(m2.s)") "Mass flux (same on both sides: conservative)";
        Real FL_rhou[n + 1](each unit="Pa") "Momentum flux leaving the cell left of face f";
        Real FR_rhou[n + 1](each unit="Pa") "Momentum flux entering the cell right of face f";

      initial equation

        if SteadyState_init then
          // Steady state on the conservative states, as in VaporCore3Eqs: rho = rho_sat(T), so der(rho) = 0 is the same
          // condition as der(T) = 0 without differentiating rho_sat(T).
          for j in 1:n loop
            der(rho[j]) = 0;
          end for;
          for j in 1:n loop
            der(rhou[j]) = 0;
          end for;
        else
          for j in 1:n loop
            T[j] = T_v0;
            rhou[j] = 0;
          end for;
        end if;
        if startup and wallSwitching == ATHOS.Components.Types.WallSwitching.Hysteresis
             then
          for j in 1:n loop
            pre(active[j]) = Kn[j] < Kn_th;
          end for;
        end if;

      equation
        assert(not startup or sigma_coll > 0, "VaporCore2Eqs: sigma_coll (collision diameter) must be set for the startup");
        assert(not startup or T_floor > Medium.Tm + 20,
          "VaporCore2Eqs: T_floor must be well above the melting point (rho_sat clamp)");

        for j in 1:n loop
          // Quasi-steady condensation rate from the axial mass-flux divergence (= Gamma_int at steady state; differs by
          // the vapour storage in transients). Gamma_int = -q/h_lv, the difference of two large kinetic terms, is much
          // stiffer and gives the same results.
          Gamma_s[j] = (aL[j + 1]*F_rho[j + 1] - aR[j]*F_rho[j])/dx[j]*Av_x[j]/wick_x[j].A_int_prime;
        end for;

        // --- Coupling with the wall ---
        for j in 1:n loop
          l_T[j] = InterfacePort[j].T;
          InterfacePort[j].Q_flow = -q_int_l[j]*wick_x[j].A_int_prime*dx[j];
          E_l_int[j] = h_l_int[j] - p[j]/rho_int[j];
          q_prime_adv[j] = -Gamma_int[j]*wick_x[j].A_int_prime*E_l_int[j];
        end for;

        // --- Saturated state ---
        for j in 1:n loop
          u[j] = rhou[j]/(rho[j] + rho_eps);
          p[j] = Medium.SaturationPressure_fun(T[j]);
          rho[j] = Medium.VaporDensity_fun(T[j]);
          m[j] = u[j]*rho[j]*Av_x[j];
          h[j] = Medium.VaporEnthalpy_fun(T[j]);
          rho_int[j] = Medium.LiquidDensity_fun(T[j]);
          h_l_int[j] = Medium.LiquidEnthalpy_fun(T[j]);
        end for;

        // --- Startup: regime, activity, face opening (all open and active without startup) ---
        for j in 1:n loop
          Kn[j] = KnFactor_x[j]*noEvent(max(T[j], T_floor))/noEvent(max(p[j], p_floor));
          if not startup then
            active[j] = true;
            w[j] = 1.0;
          elseif wallSwitching == ATHOS.Components.Types.WallSwitching.Smooth
               then
            active[j] = false;
            w[j] = ATHOS.Components.Numerics.smoothStep(log(Kn_th/Kn[j])/log(
              r_Kn));
          else
            when Kn[j] < Kn_th/r_Kn then
              active[j] = true;
            elsewhen Kn[j] > Kn_th then
              active[j] = false;
            end when;
            w[j] = if active[j] then 1.0 else 0.0;
          end if;
          w_ex[j] = if startup then ATHOS.Components.Numerics.smoothStep((l_T[j]
             - T_floor)/dT_exchange) else 1.0;
          w_x[j] = 1 - (1 - w_ex[j])*(1 - w[j]);
          T_eq[j] = if startup then noEvent(max(l_T[j], T_floor)) else l_T[j];
          rho_eq[j] = if startup then Medium.VaporDensity_fun(T_eq[j]) else rho[j];
          regime[j] = noEvent(if l_T[j] < Medium.Tm then 0.0 elseif w[j] < 0.5 then 1.0 else 2.0);
        end for;
        L_continuum = sum(w[j]*dx[j] for j in 1:n);

        // --- Inactive length (startup only): wall at x = Lhp - L_inactive; the face upstream of the front cell is opened
        // by the free fraction of that cell, the faces downstream are walls ([H] Sec. 2.7, p. 6, linear interpolation) ---
        for j in 1:n loop
          f_pool[j] = if startup then noEvent(min(1, max(0, (x[j] + dx[j]/2 - (Lhp - L_inactive))/dx[j]))) else 0;
          w_eff[j] = w[j]*(1 - f_pool[j]);
        end for;
        w_c[1] = w[1];
        for j in 2:n loop
          w_c[j] = w_c[j - 1]*w[j];
        end for;
        L_open = if startup then sum(w_c[j]*dx[j] for j in 1:n) else Lhp;

        phi[1] = 0;
        phi[n + 1] = 0;
        for f in 2:n loop
          phi[f] = w[f - 1]*w[f]*(1 - f_pool[f]);
        end for;


        for j in 1:n loop

          // --- Friction (event-free, no singular branches) ---
          mu[j] = Medium.VaporViscosity_fun(T[j]);
          // abs() is a relation in disguise: without noEvent it puts a crossing function on u[j] = 0
          // in EVERY cell, and u is exactly zero at both end caps by boundary condition.
          Re[j] = (rho[j]*noEvent(abs(u[j]))*Dwick_i_x[j])/mu[j];
          w_turb[j] = noEvent(min(1.0, max(0.0, (Re[j] - 1500)/1000)));
          // Laminar force written directly: 0.5*(64/Re)*rho*u*|u|/D = 32*mu*u/D^2
          F_fric[j] = if frictionOn then
                        (1 - w_turb[j])*(32*mu[j]*u[j]/Dwick_i_x[j]^2)
                      + w_turb[j]*(0.158*rho[j]*u[j]*noEvent(abs(u[j]))/(noEvent(max(Re[j], 1))^0.25*Dwick_i_x[j]))
                      else 0.0;

        end for;

        for j in 1:n loop

          // Interfacial HTC from kinetic theory ([H] Eq. 19, a = 1), times w_x (= 1 without startup).
          H_kin[j] = w_x[j]*(if j <= n_ev then f_dry else 1.0)*
            2*(((h[j] - h_l_int[j])^2)/(T[j]*(1/rho[j] - 1/rho_int[j])))*((Medium.Mg/(2*pi*Ru*noEvent(max(T[j], Medium.Tm))))^(1/2))*(1 - (p[j]*(1/rho[j] - 1/rho_int[j]))/(2*(h[j] - h_l_int[j])));
          // Startup, closed cells: in series with H_cap = C_lat*Av/(A'*tau); C_lat = h_lv*drho_sat/dT, with
          // drho_sat/dT ~ rho*(beta - 1)/T, beta = h_lv*M/(R*T) (Clausius-Clapeyron, ideal gas): a time scale only.
          if startup and tau_exchange_closed > 0 then
            H_cap[j] = (h[j] - h_l_int[j])*rho[j]*((h[j] - h_l_int[j])*Medium.Mg/(Ru*T[j]) - 1)/T[j]*Av_x[j]/(wick_x[j].A_int_prime*tau_exchange_closed);
            H_transf_l_int[j] = H_kin[j]*(w_eff[j] + (1 - w_eff[j])*H_cap[j]/(H_kin[j] + H_cap[j]));
          else
            H_cap[j] = 0;
            H_transf_l_int[j] = H_kin[j];
          end if;
          // Startup: wick temperature seen by the exchange floored at T_floor, so that continuum vapour reaching a wick
          // colder than T_floor condenses towards T_floor and never drives T below it (rho_sat clamp at Tm).
          T_lex[j] = T_eq[j];
          q_int_l[j] = H_transf_l_int[j]*(T[j] - T_lex[j]);
          Gamma_int[j] = (-q_int_l[j])/(h[j] - h_l_int[j] + 1e-9);

        end for;

        // --- Interfacial momentum sink, condensation only. Not in Sockeye [H] Eq. 2, which sets u_int = 0.
        // Read it as the suction part of the wall shear (asymptotic suction: tau_w = rho v_s u, so
        // -tau_w P = min(0,Gamma) A' u); evaporation gets nothing. Inviscid effect: the condenser gives
        // back 1/2 rho u^2 instead of rho u^2.
        // Smooth min(0, Gamma_s), width Gamma_eps, with Gamma_s from the mass-flux divergence.
        for j in 1:n loop
          S_mom[j] = if interfacialMomentum
                     then 0.5*(Gamma_s[j] - sqrt(Gamma_s[j]^2 + Gamma_eps^2))*wick_x[j].A_int_prime/Av_x[j]*u[j]
                     else 0.0;
        end for;

        // --- Conservation equations (rho = rho_sat(T): T is the state) ---
        for j in 1:n loop
          // Quasi-1D finite volume: each cell end of area Av_x[j] is open over the fraction aL/aR (face area
          // min of the two cells) and a step wall elsewhere, where the vapour pushes with the cell pressure p[j] (the
          // p dA/dx term). aL = aR = 1 for a uniform section. Startup: relaxation of the cells with a cold wick.
          // Sources: [LV] Eq. (6.71) p. 126 (non-uniform cells); [B] p. 3800 (face area min), p. 3799 (step wall force).
          der(rho[j]) = -(aL[j + 1]*F_rho[j + 1] - aR[j]*F_rho[j])/dx[j] + Gamma_int[j]*wick_x[j].A_int_prime/Av_x[j]
                        + (if startup then (1 - w_x[j])*(rho_eq[j] - rho[j])/tau_relax else 0);
          der(rhou[j]) = -((aL[j + 1]*FL_rhou[j + 1] + (1 - aL[j + 1])*p[j]) - (aR[j]*FR_rhou[j] + (1 - aR[j])*p[j]))/dx[j]
                        + rho[j]*g_x - F_fric[j] + S_mom[j]
                        - (if startup then (1 - w_x[j])*rhou[j]/tau_relax else 0);
        end for;

        // --- MUSCL slopes weighted by phi (zero next to a closed interior face -> locally 1st order; end caps: ghost cell) ---
        // Slopes over the centre distance: [LV] Eq. (6.75) p. 127; van Albada limiter: Numerics.limitedSlope; phi weight: ATHOS.
        // homotopy: the steady initialization with MUSCL is reached by continuation from the 1st-order problem.
        // simplified = 0 (1st order) gives the solver a continuation path; during the simulation homotopy() returns actual.
        // End caps: mirror ghost cell beyond the wall, same rho, p, T and opposite u ([LV] Sec. 7.3.3, Eq. (7.16),
        // p. 137). The one-sided differences of the scalars towards the ghost are zero, so their limited slopes are zero;
        // u goes from -u to u over the ghost-to-centre distance dx, one-sided slope 2 u/dx: the face next to the end cell
        // receives the reconstructed velocity instead of the cell average (which would be about twice the centre value
        // there with mass injection or suction, and which the open-face flux compensated with an O(rho c du) pressure jump).
        s_rho[1] = 0;  s_p[1] = 0;  s_T[1] = 0;
        s_rho[n] = 0;  s_p[n] = 0;  s_T[n] = 0;
        s_u[1] = homotopy(actual = ord*ATHOS.Components.Numerics.limitedSlope(
                2*u[1]/dx[1],
                phi[2]*(u[2] - u[1])/dist_x[2],
                eps_su), simplified = 0);
        s_u[n] = homotopy(actual = ord*ATHOS.Components.Numerics.limitedSlope(
                phi[n]*(u[n] - u[n - 1])/dist_x[n],
                -2*u[n]/dx[n],
                eps_su), simplified = 0);
        for j in 2:n - 1 loop
          s_rho[j] = homotopy(actual = ord*ATHOS.Components.Numerics.limitedSlope(
                  phi[j]*(rho[j] - rho[j - 1])/dist_x[j],
                  phi[j + 1]*(rho[j + 1] - rho[j])/dist_x[j + 1],
                  eps_srho), simplified = 0);
          s_u[j] = homotopy(actual = ord*ATHOS.Components.Numerics.limitedSlope(
                  phi[j]*(u[j] - u[j - 1])/dist_x[j],
                  phi[j + 1]*(u[j + 1] - u[j])/dist_x[j + 1],
                  eps_su), simplified = 0);
          s_p[j] = homotopy(actual = ord*ATHOS.Components.Numerics.limitedSlope(
                  phi[j]*(p[j] - p[j - 1])/dist_x[j],
                  phi[j + 1]*(p[j + 1] - p[j])/dist_x[j + 1],
                  eps_sp), simplified = 0);
          s_T[j] = homotopy(actual = ord*ATHOS.Components.Numerics.limitedSlope(
                  phi[j]*(T[j] - T[j - 1])/dist_x[j],
                  phi[j + 1]*(T[j + 1] - T[j])/dist_x[j + 1],
                  eps_sT), simplified = 0);
        end for;

        // --- End caps: walls (zero mass flux; momentum flux = cell pressure, or Riemann wall pressure with startup) ---
        // Cell pressure: ATHOS. Riemann wall: [B] Sec. 4.3 p. 3806, [LV] Sec. 7.3.3 p. 137 (Numerics.wallPressure).
        rhoL[1] = rho[1];  uL[1] = 0;  pL[1] = p[1];  TL[1] = T[1];
        rhoR[1] = rho[1];  uR[1] = if startup then u[1] - s_u[1]*dx[1]/2 else 0;  pR[1] = p[1];  TR[1] = T[1];
        cL[1] = Medium.VaporSoundSpeedSat_fun(T[1]);
        cR[1] = cL[1];
        Fo_rho[1] = 0;  Fo_rhou[1] = p[1];
        pw_L[1] = p[1];
        pw_R[1] = if startup then
          ATHOS.Components.Numerics.wallPressure(
                rho[1],
                -uR[1],
                p[1],
                cR[1],
                p_floor,
                u_eps_wall) else p[1];

        rhoL[n + 1] = rho[n];  uL[n + 1] = if startup then u[n] + s_u[n]*dx[n]/2 else 0;  pL[n + 1] = p[n];  TL[n + 1] = T[n];
        rhoR[n + 1] = rho[n];  uR[n + 1] = 0;  pR[n + 1] = p[n];  TR[n + 1] = T[n];
        cL[n + 1] = Medium.VaporSoundSpeedSat_fun(T[n]);
        cR[n + 1] = cL[n + 1];
        Fo_rho[n + 1] = 0;  Fo_rhou[n + 1] = p[n];
        pw_L[n + 1] = if startup then
          ATHOS.Components.Numerics.wallPressure(
                rho[n],
                uL[n + 1],
                p[n],
                cL[n + 1],
                p_floor,
                u_eps_wall) else p[n];
        pw_R[n + 1] = p[n];

        // --- Interior faces: MUSCL reconstruction, open-face flux, wall pressures ---
        // Primitive variables extrapolated by dx/2: [FS] App. B p. 175. Fluxes: see Numerics (sources table).
        for f in 2:n loop

          rhoL[f] = noEvent(max(rho[f - 1] + s_rho[f - 1]*dx[f - 1]/2, rho_min));
          uL[f] = u[f - 1] + s_u[f - 1]*dx[f - 1]/2;
          pL[f] = noEvent(max(p[f - 1] + s_p[f - 1]*dx[f - 1]/2, p_min));
          TL[f] = T[f - 1] + s_T[f - 1]*dx[f - 1]/2;
          cL[f] = Medium.VaporSoundSpeedSat_fun(TL[f]);

          rhoR[f] = noEvent(max(rho[f] - s_rho[f]*dx[f]/2, rho_min));
          uR[f] = u[f] - s_u[f]*dx[f]/2;
          pR[f] = noEvent(max(p[f] - s_p[f]*dx[f]/2, p_min));
          TR[f] = T[f] - s_T[f]*dx[f]/2;
          cR[f] = Medium.VaporSoundSpeedSat_fun(TR[f]);

          if startup then
            (Fo_rho[f], Fo_rhou[f]) = numFluxStartup(rhoL[f], uL[f], pL[f], cL[f], rhoR[f], uR[f], pR[f], cR[f]);
          else
            (Fo_rho[f], Fo_rhou[f]) = numFlux(rhoL[f], uL[f], pL[f], cL[f], rhoR[f], uR[f], pR[f], cR[f]);
          end if;

          // Mirror-state Riemann wall pressure (startup only): for the 2x2 barotropic system LLF and HLL give the same
          // p* = p + rho*u_n*(u_n + |u_n| + c) with c = c_sat, and zero mass flux (as for the 3Eqs).
          pw_L[f] = if startup then ATHOS.Components.Numerics.wallPressure(
                  rhoL[f],
                  uL[f],
                  pL[f],
                  cL[f],
                  p_floor,
                  u_eps_wall) else pL[f];
          pw_R[f] = if startup then ATHOS.Components.Numerics.wallPressure(
                  rhoR[f],
                  -uR[f],
                  pR[f],
                  cR[f],
                  p_floor,
                  u_eps_wall) else pR[f];

        end for;

        // --- Fluxes used by the cells (phi = 1 at every interior face without startup) ---
        // Partially open face, phi*F_open + (1 - phi)*p_wall: ATHOS (open/wall split of a face as in [B] pp. 3799-3800).
        for f in 1:n + 1 loop
          F_rho[f] = phi[f]*Fo_rho[f];
          FL_rhou[f] = phi[f]*Fo_rhou[f] + (1 - phi[f])*pw_L[f];
          FR_rhou[f] = phi[f]*Fo_rhou[f] + (1 - phi[f])*pw_R[f];
        end for;

        annotation (
          Icon(graphics={
              Rectangle(extent={{-100,60},{100,-60}}, lineColor={0,0,0}, fillColor={215,215,215}, fillPattern=FillPattern.Solid),
              Line(points={{-80,0},{80,0}}, color={0,0,0}, arrow={Arrow.None,Arrow.Filled}),
              Text(extent={{-90,50},{90,10}}, textString="vapour 2Eqs"),
              Text(extent={{-150,100},{150,70}}, textString="%name", textColor={0,0,255})}),
          Documentation(info="<html>
<p>One-dimensional saturated vapour core (2 equations: mass and momentum). The vapour is on the
  saturation curve: T is the state, p = p_sat(T), rho = rho_sat(T), so the system is barotropic and
  its characteristic speed is the saturated one (<code>Medium.VaporSoundSpeedSat_fun</code>).
  Cell-centred finite volumes, replaceable numerical flux (HLL default, LLF), optional MUSCL
  reconstruction, wall fluxes imposed directly. Sources of every numerical element (section, page, equation):
  <a href=\"modelica://ATHOS.Components.Numerics\">Numerics</a>, table \"Sources of the vapour numerics\". Interfacial heat transfer from kinetic theory
  ([H] Eq. 19); optional interfacial momentum sink on condensation (<code>interfacialMomentum</code>, off by
  default as in Sockeye).</p>
  <p>Coupling: <code>InterfacePort</code> (wick surface temperature, conductive heat q_int_l*A'*dx
  leaving the vapour side into the liquid), <code>q_prime_adv</code> (-Gamma_int*A'*E_l, W/m) and the
  inputs <code>f_dry</code>, which multiplies the interfacial coefficient in the evaporator, and
  <code>L_inactive</code> (used with startup).</p>
  <h4>Startup (<code>startup = true</code>)</h4>
  <p>Startup logic: Knudsen number
  <code>Kn = Kn_coeff k_B T/(sqrt(2) pi sigma_coll^2 p D_v)</code> in every cell, continuum activity <code>w</code>
  (binary with hysteresis, or smooth), face opening <code>phi = w_left w_right (1 - f_pool)</code>, mirror-state
  Riemann wall pressure on the closed faces ([B] Sec. 4.3; for the barotropic 2x2 system LLF and HLL
  give the same p* as for the 3Eqs, with c = c_sat), exchange with the wick on where the wick is above
  <code>T_floor</code> (<code>w_ex</code>) or the cell is in the continuum regime, relaxation to saturation at
  max(l_T, T_floor) only where the wick is below T_floor (non-conservative; vapour at T_floor, negligible inventory).
  The wick temperature seen by the exchange is floored at T_floor (<code>T_lex</code>); behind closed walls the
  kinetic HTC is in series with the latent capacity of the saturated vapour (<code>tau_exchange_closed</code>).
  Inactive length (condenser pool, L_ncg): wall at <code>Lhp - L_inactive</code>, opening of the face upstream of the
  front cell by its free fraction ([H] Sec. 2.7). Flux at the open faces: <code>LLF_FluxSmooth</code>
  (fixed, <code>numFluxStartup</code>).</p>
  <p>Why a 2Eqs startup core: in the 3-equation core the kinetic coupling of the small thermal capacity rho*cv of the
  vapour (time constant ~1e-7 s) makes the open zone very stiff. The saturated core removes that mode; its exchange acts on the latent capacity
  h_lv*drho_sat/dT, about two orders of magnitude larger. Limits of the saturation hypothesis: sonic limit with
  c_sat (lower than the frozen speed), non-equilibrium at the condensation front and in supersonic expansions.</p>
  <h4>startup = false</h4>
  <p>Every startup term is removed structurally (<code>startup</code> has Evaluate = true): w = w_ex = w_x = 1, phi = 1
  at the interior faces, f_pool = 0, no relaxation, no H_cap, T_lex = l_T, cell pressure at the end caps, floors
  1e-6 of the operating state, flux <code>numFlux</code>. For a uniform section (aL = aR = 1, per-cell quantities equal
  to the scalar ones) the equations are those of the core without startup.</p>
  <h4>Variable cross-section</h4>
  <p>Per-cell diameters (<code>Dwick_i_x</code>, ... of PartialGeometry) make the core quasi-1D: cell j has the area
  <code>Av_x[j]</code>, the interfacial area per length <code>A'_j</code> of the per-cell wick record and the local
  diameter in friction and Knudsen number. Each interior face has the open area <code>A_face</code> (min of the two
  cells, or their mean with <code>faceAreaMean</code>); the rest of each cell end is a step wall on which the vapour
  pushes with the cell pressure, which is the <code>p dA/dx</code> term of the quasi-1D equations ([B] Sec. 2: face
  area min(A<sub>i-1</sub>, A<sub>i</sub>), p. 3800; wall force -p (A<sub>out</sub> - A<sub>in</sub>), p. 3799; the mean
  face area is an option of ATHOS). At rest the scheme is exactly balanced; a uniform section reproduces the equations without area terms exactly.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
<tr><td valign=\"top\">[B]</td>
    <td valign=\"top\">R.A. Berry, R. Saurel, O. Le Metayer, <em>The Discrete Equation Method (DEM) for Fully Compressible, Two-Phase Flows in Ducts of Spatially Varying Cross-Section</em>, Nuclear Engineering and Design 240(11) (2010) 3797-3818. <a href=\"https://doi.org/10.1016/j.nucengdes.2010.08.003\">doi:10.1016/j.nucengdes.2010.08.003</a></td></tr>
<tr><td valign=\"top\">[CF]</td>
    <td valign=\"top\">Y. Cao, A. Faghri, <em>A numerical analysis of high-temperature heat pipe startup from the frozen state</em>, Journal of Heat Transfer 115(1) (1993) 247-254. <a href=\"https://doi.org/10.1115/1.2910657\">doi:10.1115/1.2910657</a></td></tr>
<tr><td valign=\"top\">[Sv]</td>
    <td valign=\"top\">R.A. Svehla, <em>Estimated Viscosities and Thermal Conductivities of Gases at High Temperatures</em>, NASA TR R-132, 1962.</td></tr>
<tr><td valign=\"top\">[LV]</td>
    <td valign=\"top\">R.J. LeVeque, <em>Finite Volume Methods for Hyperbolic Problems</em>, Cambridge University Press, 2002. <a href=\"https://doi.org/10.1017/CBO9780511791253\">doi:10.1017/CBO9780511791253</a></td></tr>
<tr><td valign=\"top\">[FS]</td>
    <td valign=\"top\">D. Furfaro, R. Saurel, <em>A simple HLLC-type Riemann solver for compressible non-equilibrium two-phase flows</em>, Computers &amp; Fluids 111 (2015) 159-178. <a href=\"https://doi.org/10.1016/j.compfluid.2015.01.016\">doi:10.1016/j.compfluid.2015.01.016</a></td></tr>
<tr><td valign=\"top\">[F]</td>
    <td valign=\"top\">A. Faghri, <em>Heat Pipe Science and Technology</em>, 2nd ed., Global Digital Press, 2016.</td></tr>
</table>
</html>"));
      end VaporCore2Eqs;

      model VaporCore3Eqs
        "Compressible 1D vapour core (mass, momentum, energy), optional frozen startup"
        extends ATHOS.Components.BaseClasses.PartialGeometry;

        import SI = Modelica.Units.SI;
        import Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_b;

        replaceable package Medium = ATHOS.Media.Sodium
          "Working fluid. Must provide VaporEnthalpyDensity_block and SaturationTemperature_fun
     (Media.Sodium and Media.Potassium do)"
          annotation (choicesAllMatching=true);

        constant Real Ru = Modelica.Constants.R;
        constant Real k_B(unit="J/K") = 1.380649e-23 "Boltzmann constant (SI 2019, exact)";
        parameter SI.Temperature Top(displayUnit="K") = 823 "Guess operating temperature (start, nominal, transient init)";
        parameter SI.Acceleration g_x = 0 "Gravitational acceleration in axial direction";
        parameter ATHOS.Wicks.WickGeometry wick(
          R_i=Rwick_i,
          R_wick_o=Rwick_o,
          R_clad_i=Rclad_i) "Capillary structure (A_int_prime is used here)";
        final parameter ATHOS.Wicks.WickGeometry wick_x[n](
          each wickType=wick.wickType,
          each t_screen=wick.t_screen,
          each meshNumber=wick.meshNumber,
          each porosity_screen=wick.porosity_screen,
          each phi_screen=wick.phi_screen,
          each poreRadiusDefinition=wick.poreRadiusDefinition,
          each r_eff_user=wick.r_eff_user,
          each K_screen=wick.K_screen,
          each d_wire=wick.d_wire,
          each N_g=wick.N_g,
          each t_land=wick.t_land,
          each D_groove=wick.D_groove,
          each grooveFriction=wick.grooveFriction,
          each groovePitchRadius=wick.groovePitchRadius,
          R_i=Rwick_i_x,
          R_wick_o=Rwick_o_x,
          R_clad_i=Rclad_i_x)
          "Per-cell copy of the wick record (local radii); identical to wick for a uniform section";

        // --- Startup switch ---
        parameter Boolean startup = false
          "true: frozen-startup logic (Knudsen moving wall, T_floor, local equilibrium of the cold cells, Riemann end walls,
     inactive length). false: plain compressible core; every startup term is removed and the equations are those of the
     core without startup"
          annotation (Evaluate=true, Dialog(group="Startup (Knudsen)"));

        parameter Boolean frictionOn = true "Enable friction in vapor phase";
        parameter Boolean secondOrder = true "true: MUSCL 2nd-order reconstruction; false: 1st-order (Godunov) reconstruction";
        parameter SI.Velocity u_nom = 100 "Velocity scale used for nominal attributes";
        parameter Boolean SteadyState_init = true
          "true: der(rho) = der(rhou) = der(rhoE) = 0 at t = 0; false: T = T_start (max(T_start, T_floor) with startup),
     u = 0, p = p_sat(T)";
        parameter SI.Temperature T_start(displayUnit="K") = Top "Initial temperature (transient initialization)";

        replaceable function numFlux = ATHOS.Components.Numerics.Euler3Eqs.HLLC_Flux
          constrainedby ATHOS.Components.Numerics.Euler3Eqs.PartialNumFlux
          "Numerical flux for the 1D vapor equations, at the open faces with startup (default HLLC, the flux used by
     Sockeye; LLF_Flux is more dissipative)"
          annotation (choicesAllMatching=true);

        // ------------------------------------------------------------------
        // --- Startup: Knudsen regime and moving wall (startup = true) ------
        // ------------------------------------------------------------------
        // Kn_j = Kn_coeff*k_B*T_j/(sqrt(2)*pi*sigma_coll^2*p_j*D_v)   (mean free path / vapour-core diameter)
        // Cell activity w_j: 0 for Kn_j >= Kn_th (non-continuum), 1 for Kn_j <= Kn_th/r_Kn (continuum).
        // Face opening phi_f = w_(f-1)*w_f: a face is a WALL as soon as one adjacent cell is not in the
        // continuum regime ([H] Sec. 2.2, p. 3: "if either of the adjacent pressures do not exceed p_th").
        parameter SI.Length sigma_coll(min=0) = 3.567e-10
          "Collision diameter of the working-fluid molecule. Default: sodium ([Sv]; value from
     L. Tutolo's Kn analysis; with D_v = 17.4 mm Kn = 1 at 549 K, Kn = 0.01 at 699 K); set it for another fluid"
          annotation (Dialog(group="Startup (Knudsen)", enable=startup));
        parameter Real Kn_coeff = 1.051
          "Coefficient of the mean free path, lambda = Kn_coeff*k_B*T/(sqrt(2)*pi*sigma^2*p) ([CF])"
          annotation (Dialog(group="Startup (Knudsen)", enable=startup));
        parameter Real Kn_th = 1 "Continuum threshold: wall wherever Kn >= Kn_th. Default 1: upper bound of the vapour transport (transition band treated as continuum); Kn_th = 0.01 (conventional continuum limit, [H], [F]) is the lower bound"
          annotation (Dialog(group="Startup (Knudsen)", enable=startup));
        parameter Real r_Kn(min=1.0001) = 1.5
          "Width of the transition band: fully continuum (w = 1) for Kn <= Kn_th/r_Kn"
          annotation (Dialog(group="Startup (Knudsen)", enable=startup));
        parameter ATHOS.Components.Types.WallSwitching wallSwitching=ATHOS.Components.Types.WallSwitching.Hysteresis
          "Hysteresis (DEFAULT, binary wall as [H]): w = 0/1, opens at Kn_th/r_Kn, closes at Kn_th. Smooth: event-free C1
     ramp of w in the band, much slower to integrate at every face opening"
          annotation (Evaluate=true, Dialog(group="Startup (Knudsen)", enable=
                startup));
        final parameter SI.Time tau_relax = 1e-2
          "Relaxation time of a non-continuum cell towards saturation at rest at max(l_T, T_floor)";
        parameter SI.Temperature T_floor(displayUnit="K") = 450
          "Lowest vapour temperature used for non-continuum cells. Must stay ABOVE 400 K, the lower clamp of
     Medium.VaporEnthalpyDensity_block (below it the EOS no longer depends on T and the 3Eqs system is singular)"
          annotation (Dialog(group="Startup (Knudsen)", enable=startup));
        final parameter SI.TemperatureDifference dT_exchange = 30
          "Width of the ramp, above T_floor, over which the interfacial exchange with the wick is switched on
     (w_ex = 0 at l_T <= T_floor, 1 at l_T >= T_floor + dT_exchange)";
        final parameter SI.Time tau_exchange_closed = 1e-3
          "H = H_kin*(w + (1 - w)*H_cap/(H_kin + H_cap)), H_cap = rho*cv*Av/(A'*tau_exchange_closed): the vapour of a
     closed cell (negligible inventory) follows its wick with ~this time constant instead of ~1e-7 s; mass and energy
     still pass through Gamma_int and q_int (conservative)";
        final parameter SI.Density rho_nominal = if startup then Medium.VaporDensity_fun(T_floor) else rho_nom
          "Nominal of the conservative states (rho; rho*u and rho*E scale with it). Startup default: the saturated density at
     T_floor, i.e. the state of the non-continuum cells, 7-8 orders of magnitude below the operating one. With the
     operating value as nominal the absolute error tolerance (tol*nominal) would be larger than the whole state of
     those cells, and rho*E there would be pure noise (p = (h - E)*rho can then turn negative)";
        parameter Real exchangeOn[n] = fill(1.0, n)
          "TEST HOOK: per-cell multiplier of the interfacial mass and heat exchange (1 = physical, the default; 0 switches the
     exchange off in that cell, e.g. a vapour-only nozzle test in which the vapour must expand isentropically)"
          annotation (Dialog(tab="Advanced"));

        // --- Coupling ---
        input Real f_dry "Dry-out multiplier on the evaporator interfacial transfer (1 = wet, 0 = dry)";
        input SI.Length L_inactive
          "Inactive length at the condenser end (pool + fixed L_ncg, from the heat pipe; used with startup = true): the core
     is walled at x = Lhp - L_inactive, the face upstream of the front cell opened by the free fraction of that cell
     ([H] Sec. 2.7)";
        HeatPort_b InterfacePort[n]
          "Wick inner surface, one element per axial cell: T = T_l, Q_flow = -q_int_l*A'*dx"
          annotation (Placement(transformation(extent={{-10,-110},{10,-90}})));
        Modelica.Blocks.Interfaces.RealOutput q_prime_adv[n](each unit="W/m")
          "Advective power per unit length carried by the liquid across the interface, -Gamma_int*A'*E_l"
          annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=270, origin={60,-110})));

        // ----------------------------------------------
        // --- Scaling: start/nominal derived from Top ---
        // ----------------------------------------------
        final parameter SI.Pressure pop = Medium.SaturationPressure_fun(Top) "Guess operating pressure";
        final parameter SI.Density rho_nom = Medium.VaporDensity_fun(Top) "Vapor density scale";
        final parameter Real rhou_nom(unit="kg/(m2.s)") = rho_nom*u_nom "Momentum-density scale";
        final parameter SI.SpecificEnthalpy h_nom = Medium.VaporEnthalpy_fun(Top) "Enthalpy scale";
        final parameter SI.SpecificEnergy E_nom = h_nom - pop/rho_nom "Specific total energy scale (u = 0)";
        final parameter Real rhoE_nom(unit="J/m3") = rho_nom*E_nom "Energy-density scale";
        final parameter SI.SpecificEnthalpy hlv_nom = h_nom - Medium.LiquidEnthalpy_fun(Top) "Latent heat scale";
        final parameter SI.Temperature T_v0 = if startup then max(T_start, T_floor) else T_start
          "Initial vapour temperature (transient init)";
        // Startup floors: well BELOW the saturation state at T_floor, so that they never act on a cell in equilibrium
        // there (the floors without startup, 1e-6*pop, are ABOVE p_sat(T_floor) and would make the non-continuum cells
        // inconsistent).
        final parameter SI.Pressure p_floor = 1e-3*Medium.SaturationPressure_fun(T_floor) "Startup pressure floor";
        final parameter SI.Density rho_floor = 1e-3*Medium.VaporDensity_fun(T_floor) "Startup density floor";
        final parameter SI.Density rho_eps = if startup then 1e-3*rho_floor else 1e-9 "Guard of u = rho*u/(rho + rho_eps), E = rho*E/(rho + rho_eps)";
        final parameter SI.Density rho_min = if startup then rho_floor else 1e-6*rho_nom "Floor of the face densities";
        final parameter SI.Pressure p_min = if startup then p_floor else 1e-6*pop "Floor of the cell and face pressures";
        final parameter SI.Temperature T_min = if startup then 0 else 400 "min attribute of T, T_int, T_l";
        final parameter Real KnFactor_x[n](each unit="Pa") = {Kn_coeff*k_B/(sqrt(2)*pi*sigma_coll^2*Dwick_i_x[j]) for j in 1:n}
          "Per-cell Kn = KnFactor_x*T/p (local vapour-core diameter)";
        final parameter Integer nEq = if startup then n else 1
          "Number of local-equilibrium EOS blocks (startup: one per cell; otherwise ONE block with constant inputs, since
     Dymola does not support a zero-sized array of components)";

        // --- Variables ---
        // Conservative states
        SI.Density rho[n](each start=rho_nom, each nominal=rho_nominal, each displayUnit="kg/m3") "Vapor density";
        Real rhou[n](each unit="kg/(m2.s)", each start=0, each nominal=rho_nominal*u_nom) "Vapor momentum density rho*u";
        Real rhoE[n](each unit="J/m3", each start=rhoE_nom, each nominal=rho_nominal*E_nom) "Vapor total energy density rho*E";
        // Auxiliary variables
        SI.Velocity u[n](each nominal=u_nom) "Vapor velocity";
        SI.SpecificEnergy E[n](each start=E_nom, each nominal=E_nom) "Vapor specific total energy";
        SI.Pressure p[n](each start=pop, each nominal=pop, each displayUnit="Pa") "Vapor pressure";
        SI.Temperature T[n](each start=Top, each nominal=Top, each displayUnit="K", each min=T_min) "Vapor temperature";
        SI.SpecificEnthalpy h[n](each start=h_nom, each nominal=h_nom) "Vapor specific enthalpy";

        // Vapor EOS: quasi-chemical equilibrium blocks from the Medium.
        // Replaceable component: redeclare to use another implementation with the
        // same interface (p_in, T_in -> rho, h).
        replaceable Medium.VaporEnthalpyDensity_block calcEnthalpyDensity[n] "Vapor EOS blocks";
        replaceable Medium.VaporEnthalpyDensity_block calcEquilibrium[nEq]
          "EOS blocks of the local equilibrium state of the non-continuum cells (saturation at T_eq, at rest). Without startup:
     one dummy block at (pop, Top), parameter inputs only, outside the dynamic equations";

        // --- Startup variables (without startup: w = w_ex = w_x = 1, phi = 1 inside, f_pool = 0, L_open = Lhp) ---
        Real Kn[n] "Knudsen number of the vapour in each cell (diagnostic without startup)";
        Real w[n] "Continuum activity from Knudsen: 1 = continuum, 0 = rarefied (the cell is closed by walls)";
        Real w_ex[n]
          "Interfacial-exchange activity from the wick temperature: 0 = wick below T_floor (no exchange, the cell relaxes
     to the floor state), 1 = exchange with the wick fully on (also behind the walls, as in [H])";
        Real H_kin[n](each unit="W/(m2.K)", each nominal=1e4) "Kinetic-theory interfacial HTC ([H] Eq. 19) times w_x";
        Real H_cap[n](each unit="W/(m2.K)") "Closed-cell exchange conductance (0 without startup or if tau_exchange_closed = 0)";
        final parameter Real cv_mono(unit="J/(kg.K)") = 1.5*Ru/Medium.Mg "Monatomic ideal-gas cv, scale of H_cap only";
        Real w_x[n]
          "Weight of the interfacial exchange actually used, 1 - (1 - w_ex)*(1 - w): on if the wick is above T_floor OR
     the cell holds continuum vapour (vapour reaching a cold wick condenses on it); the relaxation weight is 1 - w_x";
        Real phi[n + 1] "Face opening: 1 = open, 0 = wall (phi[1] = phi[n+1] = 0, end caps)";
        Boolean active[n] "Hysteresis state (startup with wallSwitching = Hysteresis only)";
        SI.Temperature T_eq[n] "Local equilibrium temperature, max(T_l, T_floor)";
        SI.Pressure p_eq[n] "Saturation pressure at T_eq (= p without startup)";
        SI.Density rho_eq[n] "Equilibrium density (= rho without startup)";
        Real rhoE_eq[n](each unit="J/m3") "Equilibrium total energy density, u = 0 (= rhoE without startup)";
        Real regime[n]
          "Diagnostic: 0 = wick below the melting point, 1 = rarefied/transition (Kn > Kn_th), 2 = continuum";
        SI.Length L_continuum "Length of vapour core in the continuum regime, sum(w*dx)";
        Real f_pool[n] "Fraction of each cell inside the inactive length (pool): 0 = free, 1 = fully inactive";
        Real w_eff[n] "Weight of the open-cell (kinetic) exchange, w*(1 - f_pool); the rest goes through H_cap";
        Real w_c[n] "Cumulative continuum activity from the evaporator end cap, w[1]*...*w[j]";
        SI.Length L_open "Length of the contiguous continuum region from the evaporator end cap (Lhp without startup)";

        // --- Interfacial variables ---
        SI.Pressure p_int[n](each start=pop, each nominal=pop) "Interfacial pressure (= vapor pressure, [H] Eq. 10)";
        SI.Temperature T_int[n](each start=Top, each nominal=Top, each min=T_min) "Interfacial temperature T_sat(p_int)";
        SI.Density rho_int[n](each start=rho_nom, each nominal=rho_nom) "Saturated vapor density at T_int";
        SI.SpecificEnthalpy h_int[n](each nominal=h_nom) "Saturated vapor enthalpy at T_int";
        SI.SpecificEnergy E_int[n](each start=E_nom, each nominal=E_nom) "Vapor interfacial specific total energy";
        SI.Temperature T_l[n](each start=if startup then T_start else Top, each nominal=Top, each min=T_min) "Liquid temperature at the wick inner surface";
        SI.Density rho_l_int[n] "Liquid density at T_int";
        SI.SpecificEnthalpy h_l_int[n] "Liquid enthalpy at T_int";
        SI.SpecificEnergy E_l_int[n](each nominal=hlv_nom) "Liquid interfacial specific total energy";
        Real H_transf_l_int[n](each unit="W/(m2.K)", each nominal=1e5) "Interfacial heat transfer coefficient";
        Real q_int[n](each unit="W/m2") "Heat flux from interface to vapor";
        Real q_int_l[n](each unit="W/m2") "Heat flux from interface to liquid";
        Real Gamma_int[n](each unit="kg/(m2.s)", each nominal=1e-2) "Interfacial mass flux (liquid -> vapor)";

        // --- Friction ---
        SI.DynamicViscosity mu[n] "Vapor dynamic viscosity";
        Real Re[n] "Axial vapor Reynolds number";
        Real w_turb[n] "Laminar-turbulent blending weight (0..1)";
        Real F_fric[n](each unit="N/m3") "Viscous force density";

        // ------------------------------------------
        // --- Numerical FV scheme (vapor, 1D) ------
        // ------------------------------------------
        final parameter Real ord = if secondOrder then 1.0 else 0.0;
        // Guards of the van Albada limiter (Numerics.limitedSlope): for |a|, |b| << eps the slope tends to (a + b)/2, no limiting.
        // rho, p, T (E): 1e-3 of the scale over Lhp (T: 0.75 K/m at 900 K and 1.2 m, ~4 mK over a 5 mm cell), so differences
        // between neighbouring cells of the order of the solver error do not switch the limiter (on a flat profile a smaller
        // guard makes the integration much slower). u: 1e-8.
        final parameter Real eps_srho(unit="kg/m4") = 1e-3*(if startup then rho_floor else rho_nom)/Lhp;
        final parameter Real eps_su(unit="1/s") = 1e-8*u_nom/Lhp;
        final parameter Real eps_sp(unit="Pa/m") = 1e-3*(if startup then p_floor else pop)/Lhp;
        final parameter Real eps_sT(unit="K/m") = 1e-3*Top/Lhp;
        final parameter Real eps_sE(unit="J/(kg.m)") = 1e-3*E_nom/Lhp;

        Real s_rho[n](each unit="kg/m4") "Limited slope of rho";
        Real s_u[n](each unit="1/s") "Limited slope of u";
        Real s_p[n](each unit="Pa/m") "Limited slope of p";
        Real s_T[n](each unit="K/m") "Limited slope of T";
        Real s_E[n](each unit="J/(kg.m)") "Limited slope of E";
        // Reconstructed left/right states at axial faces (1 = evaporator-end wall, n+1 = condenser-end wall)
        SI.Density rhoL[n + 1](each nominal=rho_nom), rhoR[n + 1](each nominal=rho_nom);
        SI.Velocity uL[n + 1](each nominal=u_nom), uR[n + 1](each nominal=u_nom);
        SI.Pressure pL[n + 1](each nominal=pop), pR[n + 1](each nominal=pop);
        SI.Temperature TL[n + 1](each nominal=Top), TR[n + 1](each nominal=Top);
        SI.SpecificEnergy EL[n + 1](each nominal=E_nom), ER[n + 1](each nominal=E_nom);
        SI.Velocity cL[n + 1], cR[n + 1] "Frozen sound speeds (appropriate for the full Euler system)";
        // Open-face numerical flux and the one-sided fluxes actually used by the cells
        Real Fo_rho[n + 1](each unit="kg/(m2.s)") "Open-face mass flux";
        Real Fo_rhou[n + 1](each unit="Pa") "Open-face momentum flux";
        Real Fo_rhoE[n + 1](each unit="W/m2") "Open-face energy flux";
        SI.Pressure pw_L[n + 1] "Wall pressure seen by the cell LEFT of face f (mirror-state Riemann)";
        SI.Pressure pw_R[n + 1] "Wall pressure seen by the cell RIGHT of face f (mirror-state Riemann)";
        Real F_rho[n + 1](each unit="kg/(m2.s)") "Mass flux (same on both sides: conservative)";
        Real F_rhoE[n + 1](each unit="W/m2") "Energy flux (same on both sides: conservative)";
        Real FL_rhou[n + 1](each unit="Pa") "Momentum flux leaving the cell left of face f";
        Real FR_rhou[n + 1](each unit="Pa") "Momentum flux entering the cell right of face f";

      initial equation

        if SteadyState_init then
          for j in 1:n loop
            der(rho[j]) = 0;
            der(rhou[j]) = 0;
            der(rhoE[j]) = 0;
          end for;
        else
          for j in 1:n loop
            T[j] = T_v0;
            u[j] = 0;
            p[j] = Medium.SaturationPressure_fun(T_v0);
          end for;
        end if;
        if startup and wallSwitching == ATHOS.Components.Types.WallSwitching.Hysteresis
             then
          for j in 1:n loop
            pre(active[j]) = Kn[j] < Kn_th;
          end for;
        end if;

      equation
        assert(not startup or sigma_coll > 0, "VaporCore3Eqs: sigma_coll (collision diameter) must be set for the startup");
        assert(not startup or T_floor > 400, "VaporCore3Eqs: T_floor must be above 400 K, the lower clamp of the vapour EOS block");

        // --- Coupling with the wall ---
        for j in 1:n loop
          T_l[j] = InterfacePort[j].T;
          InterfacePort[j].Q_flow = -q_int_l[j]*wick_x[j].A_int_prime*dx[j];
          E_l_int[j] = h_l_int[j] - p_int[j]/rho_l_int[j];
          q_prime_adv[j] = -Gamma_int[j]*wick_x[j].A_int_prime*E_l_int[j];
        end for;

        // --- Vapor EOS (quasi-chemical equilibrium: monomers/dimers/tetramers) ---
        for j in 1:n loop
          calcEnthalpyDensity[j].p_in = p[j];
          calcEnthalpyDensity[j].T_in = T[j];
          h[j] = calcEnthalpyDensity[j].h;
          rho[j] = calcEnthalpyDensity[j].rho;
        end for;

        for j in 1:n loop
          u[j] = rhou[j]/(rho[j] + rho_eps);
          E[j] = rhoE[j]/(rho[j] + rho_eps);
          p[j] = noEvent(max(p_min, (h[j] + 0.5*u[j]^2 - E[j])*rho[j]));
        end for;

        // ------------------------------------------------------------------
        // --- Startup: regime, activity, face opening, local equilibrium ----
        // ------------------------------------------------------------------
        for j in 1:n loop
          Kn[j] = KnFactor_x[j]*noEvent(max(T[j], T_floor))/noEvent(max(p[j], p_floor));
          if not startup then
            active[j] = true;
            w[j] = 1.0;
          elseif wallSwitching == ATHOS.Components.Types.WallSwitching.Smooth
               then
            active[j] = false;
            w[j] = ATHOS.Components.Numerics.smoothStep(log(Kn_th/Kn[j])/log(
              r_Kn));
          else
            when Kn[j] < Kn_th/r_Kn then
              active[j] = true;
            elsewhen Kn[j] > Kn_th then
              active[j] = false;
            end when;
            w[j] = if active[j] then 1.0 else 0.0;
          end if;
          T_eq[j] = if startup then noEvent(max(T_l[j], T_floor)) else T_l[j];
          w_ex[j] = if startup then ATHOS.Components.Numerics.smoothStep((T_l[j]
             - T_floor)/dT_exchange) else 1.0;
          w_x[j] = 1 - (1 - w_ex[j])*(1 - w[j]);
          regime[j] = noEvent(if T_l[j] < Medium.Tm then 0.0 elseif w[j] < 0.5 then 1.0 else 2.0);
        end for;
        if startup then
          for j in 1:nEq loop
            p_eq[j] = Medium.SaturationPressure_fun(T_eq[j]);
            calcEquilibrium[j].p_in = p_eq[j];
            calcEquilibrium[j].T_in = T_eq[j];
            rho_eq[j] = calcEquilibrium[j].rho;
            rhoE_eq[j] = calcEquilibrium[j].rho*calcEquilibrium[j].h - p_eq[j];
          end for;
        else
          // Dummy block (Dymola: no zero-sized component arrays): constant inputs, used by no other equation
          calcEquilibrium[1].p_in = pop;
          calcEquilibrium[1].T_in = Top;
          for j in 1:n loop
            p_eq[j] = p[j];
            rho_eq[j] = rho[j];
            rhoE_eq[j] = rhoE[j];
          end for;
        end if;
        L_continuum = sum(w[j]*dx[j] for j in 1:n);

        // --- Inactive length (startup only): wall at x = Lhp - L_inactive; the face upstream of the front cell is opened
        // by the free fraction of that cell, the faces downstream are walls ([H] Sec. 2.7, p. 6, linear interpolation) ---
        for j in 1:n loop
          f_pool[j] = if startup then noEvent(min(1, max(0, (x[j] + dx[j]/2 - (Lhp - L_inactive))/dx[j]))) else 0;
          w_eff[j] = w[j]*(1 - f_pool[j]);
        end for;
        w_c[1] = w[1];
        for j in 2:n loop
          w_c[j] = w_c[j - 1]*w[j];
        end for;
        L_open = if startup then sum(w_c[j]*dx[j] for j in 1:n) else Lhp;

        phi[1] = 0;
        phi[n + 1] = 0;
        for f in 2:n loop
          phi[f] = w[f - 1]*w[f]*(1 - f_pool[f]);
        end for;


        // --- Friction (event-free, no singular branches) ---
        for j in 1:n loop
          mu[j] = Medium.VaporViscosity_fun(T[j]);
          // abs() is a relation in disguise: noEvent avoids a crossing function on u[j] = 0 in every
          // cell (u is exactly zero at both end caps). Safe: abs() is continuous.
          Re[j] = (rho[j]*noEvent(abs(u[j]))*Dwick_i_x[j])/mu[j];
          w_turb[j] = noEvent(min(1.0, max(0.0, (Re[j] - 1500)/1000)));
          // Laminar force written directly: 0.5*(64/Re)*rho*u*|u|/D = 32*mu*u/D^2 (linear in u, no 1/Re singularity)
          F_fric[j] = if frictionOn then
                        (1 - w_turb[j])*(32*mu[j]*u[j]/Dwick_i_x[j]^2)
                      + w_turb[j]*(0.158*rho[j]*u[j]*noEvent(abs(u[j]))/(noEvent(max(Re[j], 1))^0.25*Dwick_i_x[j]))
                      else 0.0;
        end for;

        // --- Interfacial coupling ([H] Eqs. 10-22) ---
        for j in 1:n loop

          p_int[j] = p[j];
          // Explicit inversion of the saturation curve: no nonlinear equation per cell
          T_int[j] = Medium.SaturationTemperature_fun(p_int[j]);
          h_int[j] = Medium.VaporEnthalpy_fun(T_int[j]);
          rho_int[j] = Medium.VaporDensity_fun(T_int[j]);
          E_int[j] = h_int[j] - p_int[j]/rho_int[j];
          rho_l_int[j] = Medium.LiquidDensity_fun(T_int[j]);
          h_l_int[j] = Medium.LiquidEnthalpy_fun(T_int[j]);

          // Interfacial HTC from kinetic theory ([H] Eq. 19, a = 1); f_dry fades it out in a
          // dried-out evaporator (capillaryFeedback = true), exactly as in VaporCore2Eqs. Times w_x (= 1 without
          // startup): with startup the exchange is on wherever the wick is above T_floor (+ ramp) or the cell holds
          // continuum vapour, ALSO behind the walls ([H]: the cells behind the wall keep their equations).
          // NOT w (Knudsen): switching a coefficient of ~1e4 W/(m2 K) on exactly where the walls open makes the
          // activation very stiff.
          H_kin[j] = exchangeOn[j]*w_x[j]*(if j <= n_ev then f_dry else 1.0)*
            2*(((h_int[j] - h_l_int[j])^2)/(T_int[j]*(1/rho_int[j] - 1/rho_l_int[j])))*((Medium.Mg/(2*pi*Ru*max(400, T_int[j])))^(1/2))*(1 - (p_int[j]*(1/rho_int[j] - 1/rho_l_int[j]))/(2*(h_int[j] - h_l_int[j])));
          // Startup: conductance blend H = H_kin*(w + (1 - w)*H_cap/(H_kin + H_cap)). Open, continuum cells
          // (w = 1): H = H_kin. Closed cells (w = 0): H_kin in series with H_cap = rho*cv*Av/(A'*tau_exchange_closed), i.e.
          // the vapour of a closed cell (negligible inventory) follows its wick with time constant ~tau_exchange_closed
          // instead of ~1e-7 s. Still Gamma_int/q_int: mass and energy conserved.
          if startup and tau_exchange_closed > 0 then
            H_cap[j] = noEvent(max(rho[j], rho_floor))*cv_mono*Av_x[j]/(wick_x[j].A_int_prime*tau_exchange_closed);
            H_transf_l_int[j] = H_kin[j]*(w_eff[j] + (1 - w_eff[j])*H_cap[j]/(H_kin[j] + H_cap[j]));
          else
            H_cap[j] = 0;
            H_transf_l_int[j] = H_kin[j];
          end if;
          // Heat fluxes from the interface to each phase
          q_int[j] = H_transf_l_int[j]*(T_int[j] - T[j]);
          q_int_l[j] = H_transf_l_int[j]*(T_int[j] - T_l[j]);
          // Interfacial mass flux ([H] Eq. 22)
          Gamma_int[j] = -(q_int[j] + q_int_l[j])/max(1e-9, h_int[j] - h_l_int[j]);

        end for;

        // --- Conservation equations (with gravity) ---
        // Cell j sees face j (left, flux from FR_*) and face j+1 (right, flux from FL_*). Mass and energy fluxes are
        // single-valued (conservative); the momentum flux differs on the two sides of a (partially) closed face by
        // the force the wall exerts on the vapour. Quasi-1D: open fractions aL/aR (= 1 for a uniform section),
        // step walls at the cell pressure. Startup: cells whose wick is below T_floor relax to rest at the floor state.
        // Sources: [LV] Eq. (6.71) p. 126 (non-uniform cells); [B] p. 3800 (face area min), p. 3799 (step wall force).
        for j in 1:n loop
          der(rho[j]) = -(aL[j + 1]*F_rho[j + 1] - aR[j]*F_rho[j])/dx[j] + Gamma_int[j]*wick_x[j].A_int_prime/Av_x[j]
                        + (if startup then (1 - w_x[j])*(rho_eq[j] - rho[j])/tau_relax else 0);
          der(rhou[j]) = -((aL[j + 1]*FL_rhou[j + 1] + (1 - aL[j + 1])*p[j]) - (aR[j]*FR_rhou[j] + (1 - aR[j])*p[j]))/dx[j]
                        + rho[j]*g_x - F_fric[j]
                        - (if startup then (1 - w_x[j])*rhou[j]/tau_relax else 0);
          der(rhoE[j]) = -(aL[j + 1]*F_rhoE[j + 1] - aR[j]*F_rhoE[j])/dx[j] + rhou[j]*g_x + (q_int[j] + Gamma_int[j]*E_int[j])*wick_x[j].A_int_prime/Av_x[j]
                        + (if startup then (1 - w_x[j])*(rhoE_eq[j] - rhoE[j])/tau_relax else 0);
        end for;

        // --- MUSCL slopes: one-sided differences across a (partially) closed face are weighted by phi, so the
        // limiter returns (practically) zero next to a closed interior face (locally 1st order); end caps: ghost cell ---
        // Slopes over the centre distance: [LV] Eq. (6.75) p. 127; van Albada limiter: Numerics.limitedSlope; phi weight: ATHOS.
        // homotopy: the steady initialization with MUSCL is reached by continuation from the 1st-order problem.
        // simplified = 0 (1st order) gives the solver a continuation path; during the simulation homotopy() returns actual.
        // End caps: mirror ghost cell beyond the wall, same rho, p, T, E and opposite u ([LV] Sec. 7.3.3, Eq. (7.16),
        // p. 137). The one-sided differences of the scalars towards the ghost are zero, so their limited slopes are zero;
        // u goes from -u to u over the ghost-to-centre distance dx, one-sided slope 2 u/dx: the face next to the end cell
        // receives the reconstructed velocity instead of the cell average (which would be about twice the centre value
        // there with mass injection or suction, and which the open-face flux compensated with an O(rho c du) pressure jump).
        s_rho[1] = 0;  s_p[1] = 0;  s_T[1] = 0;  s_E[1] = 0;
        s_rho[n] = 0;  s_p[n] = 0;  s_T[n] = 0;  s_E[n] = 0;
        s_u[1] = homotopy(actual = ord*ATHOS.Components.Numerics.limitedSlope(
                2*u[1]/dx[1],
                phi[2]*(u[2] - u[1])/dist_x[2],
                eps_su), simplified = 0);
        s_u[n] = homotopy(actual = ord*ATHOS.Components.Numerics.limitedSlope(
                phi[n]*(u[n] - u[n - 1])/dist_x[n],
                -2*u[n]/dx[n],
                eps_su), simplified = 0);
        for j in 2:n - 1 loop
          s_rho[j] = homotopy(actual = ord*ATHOS.Components.Numerics.limitedSlope(
                  phi[j]*(rho[j] - rho[j - 1])/dist_x[j],
                  phi[j + 1]*(rho[j + 1] - rho[j])/dist_x[j + 1],
                  eps_srho), simplified = 0);
          s_u[j] = homotopy(actual = ord*ATHOS.Components.Numerics.limitedSlope(
                  phi[j]*(u[j] - u[j - 1])/dist_x[j],
                  phi[j + 1]*(u[j + 1] - u[j])/dist_x[j + 1],
                  eps_su), simplified = 0);
          s_p[j] = homotopy(actual = ord*ATHOS.Components.Numerics.limitedSlope(
                  phi[j]*(p[j] - p[j - 1])/dist_x[j],
                  phi[j + 1]*(p[j + 1] - p[j])/dist_x[j + 1],
                  eps_sp), simplified = 0);
          s_T[j] = homotopy(actual = ord*ATHOS.Components.Numerics.limitedSlope(
                  phi[j]*(T[j] - T[j - 1])/dist_x[j],
                  phi[j + 1]*(T[j + 1] - T[j])/dist_x[j + 1],
                  eps_sT), simplified = 0);
          s_E[j] = homotopy(actual = ord*ATHOS.Components.Numerics.limitedSlope(
                  phi[j]*(E[j] - E[j - 1])/dist_x[j],
                  phi[j + 1]*(E[j + 1] - E[j])/dist_x[j + 1],
                  eps_sE), simplified = 0);
        end for;

        // --- End caps: walls (zero mass/energy flux; momentum flux = cell pressure, or Riemann wall pressure with startup) ---
        // Cell pressure: ATHOS. Riemann wall: [B] Sec. 4.3 p. 3806, [LV] Sec. 7.3.3 p. 137 (Numerics.wallPressure).
        rhoL[1] = rho[1];  uL[1] = 0;  pL[1] = p[1];  TL[1] = T[1];  EL[1] = E[1];
        rhoR[1] = rho[1];  uR[1] = if startup then u[1] - s_u[1]*dx[1]/2 else 0;  pR[1] = p[1];  TR[1] = T[1];  ER[1] = E[1];
        cL[1] = Medium.VaporSoundSpeed_fun(T[1]);
        cR[1] = cL[1];
        Fo_rho[1] = 0;  Fo_rhou[1] = p[1];  Fo_rhoE[1] = 0;
        pw_L[1] = p[1];
        pw_R[1] = if startup then
          ATHOS.Components.Numerics.wallPressure(
                rho[1],
                -uR[1],
                p[1],
                cR[1],
                p_floor) else p[1];

        rhoL[n + 1] = rho[n];  uL[n + 1] = if startup then u[n] + s_u[n]*dx[n]/2 else 0;  pL[n + 1] = p[n];  TL[n + 1] = T[n];  EL[n + 1] = E[n];
        rhoR[n + 1] = rho[n];  uR[n + 1] = 0;  pR[n + 1] = p[n];  TR[n + 1] = T[n];  ER[n + 1] = E[n];
        cL[n + 1] = Medium.VaporSoundSpeed_fun(T[n]);
        cR[n + 1] = cL[n + 1];
        Fo_rho[n + 1] = 0;  Fo_rhou[n + 1] = p[n];  Fo_rhoE[n + 1] = 0;
        pw_L[n + 1] = if startup then
          ATHOS.Components.Numerics.wallPressure(
                rho[n],
                uL[n + 1],
                p[n],
                cL[n + 1],
                p_floor) else p[n];
        pw_R[n + 1] = p[n];

        // --- Interior faces: MUSCL reconstruction of primitives, replaceable open-face flux, wall pressures ---
        // Primitive variables extrapolated by dx/2: [FS] App. B p. 175. Fluxes: see Numerics (sources table).
        for f in 2:n loop

          rhoL[f] = noEvent(max(rho[f - 1] + s_rho[f - 1]*dx[f - 1]/2, rho_min));
          uL[f] = u[f - 1] + s_u[f - 1]*dx[f - 1]/2;
          pL[f] = noEvent(max(p[f - 1] + s_p[f - 1]*dx[f - 1]/2, p_min));
          TL[f] = T[f - 1] + s_T[f - 1]*dx[f - 1]/2;
          EL[f] = E[f - 1] + s_E[f - 1]*dx[f - 1]/2;
          cL[f] = Medium.VaporSoundSpeed_fun(TL[f]);

          rhoR[f] = noEvent(max(rho[f] - s_rho[f]*dx[f]/2, rho_min));
          uR[f] = u[f] - s_u[f]*dx[f]/2;
          pR[f] = noEvent(max(p[f] - s_p[f]*dx[f]/2, p_min));
          TR[f] = T[f] - s_T[f]*dx[f]/2;
          ER[f] = E[f] - s_E[f]*dx[f]/2;
          cR[f] = Medium.VaporSoundSpeed_fun(TR[f]);

          (Fo_rho[f], Fo_rhou[f], Fo_rhoE[f]) = numFlux(rhoL[f], uL[f], pL[f], EL[f], cL[f], rhoR[f], uR[f], pR[f], ER[f], cR[f]);

          // Mirror-state Riemann problem at a wall ([B] Sec. 4.3, startup only): for LLF, HLL and HLLC alike it gives
          // zero mass and energy flux and the momentum flux p* = p + rho*u_n*(u_n + |u_n| + c), u_n = velocity
          // towards the wall.
          pw_L[f] = if startup then ATHOS.Components.Numerics.wallPressure(
                  rhoL[f],
                  uL[f],
                  pL[f],
                  cL[f],
                  p_floor) else pL[f];
          pw_R[f] = if startup then ATHOS.Components.Numerics.wallPressure(
                  rhoR[f],
                  -uR[f],
                  pR[f],
                  cR[f],
                  p_floor) else pR[f];

        end for;

        // --- Fluxes used by the cells (phi = 1 at every interior face without startup) ---
        // Partially open face, phi*F_open + (1 - phi)*p_wall: ATHOS (open/wall split of a face as in [B] pp. 3799-3800).
        for f in 1:n + 1 loop
          F_rho[f] = phi[f]*Fo_rho[f];
          F_rhoE[f] = phi[f]*Fo_rhoE[f];
          FL_rhou[f] = phi[f]*Fo_rhou[f] + (1 - phi[f])*pw_L[f];
          FR_rhou[f] = phi[f]*Fo_rhou[f] + (1 - phi[f])*pw_R[f];
        end for;

        annotation (
          Icon(graphics={
              Rectangle(extent={{-100,60},{100,-60}}, lineColor={0,0,0}, fillColor={215,215,215}, fillPattern=FillPattern.Solid),
              Line(points={{-80,0},{80,0}}, color={0,0,0}, arrow={Arrow.None,Arrow.Filled}),
              Text(extent={{-90,50},{90,10}}, textString="vapour 3Eqs"),
              Text(extent={{-150,100},{150,70}}, textString="%name", textColor={0,0,255})}),
          Documentation(info="<html>
<p>One-dimensional compressible vapour core of the Sockeye LCVF model ([H] Eqs. 1-3): mass, momentum and total energy, with gravity. EOS from the quasi-chemical equilibrium
  block of the Medium (monomer/dimer/tetramer); interfacial temperature
  T_int = T_sat(p) computed explicitly; kinetic-theory interfacial transfer (Eqs. 10-22).
  Replaceable numerical flux (HLLC default, LLF) with optional MUSCL reconstruction; frozen sound
  speed in the wave estimates. Sources of every numerical element (section, page, equation):
  <a href=\"modelica://ATHOS.Components.Numerics\">Numerics</a>, table \"Sources of the vapour numerics\".</p>
  <p>Coupling as <code>VaporCore2Eqs</code>: <code>InterfacePort</code>, <code>q_prime_adv</code>,
  inputs <code>f_dry</code> and <code>L_inactive</code> (used with startup).</p>
  <h4>Startup (<code>startup = true</code>): regimes</h4>
  <p>Startup treatment of [H] Sec. 2.2, driven by the Knudsen number: <code>Kn = Kn_coeff k_B T/(sqrt(2) pi sigma_coll^2 p D_v)</code> in
  every cell. A cell is in the continuum regime (activity <code>w = 1</code>) for <code>Kn &le; Kn_th/r_Kn</code> and
  non-continuum (<code>w = 0</code>) for <code>Kn &ge; Kn_th</code> (default Kn_th = 1; 0.01 = conventional continuum
  limit, lower bound of the vapour transport). A face is open with <code>phi = w_left*w_right</code>: it becomes a WALL
  as soon as one adjacent cell is not in the continuum regime, which is the rule of [H] (\"either of the
  adjacent pressures do not exceed p_th\") with p_th from Knudsen. The wall therefore moves with the continuum front.
  <code>wallSwitching</code>: Hysteresis (w = 0/1, opens at Kn_th/r_Kn, closes at Kn_th, one event per switch) or
  Smooth (C1 ramp of w in the band, no events).</p>
  <h4>Startup: wall flux</h4>
  <p>Mirror state (same rho, p, opposite normal velocity) and Riemann problem, [B] Sec. 4.3, p. 3806: zero mass and energy flux, momentum flux equal to the wall pressure. For the mirror state
  LLF, HLL and HLLC all give <code>p* = p + rho u_n (u_n + |u_n| + c)</code> (Numerics.wallPressure). On a
  partially open face the mass and energy fluxes are <code>phi F_open</code> on BOTH sides (conservative)
  and the momentum fluxes are <code>phi F_open + (1-phi) p*_side</code>: the difference is the force of the
  wall on the vapour (choice of ATHOS: the open/wall split of a face of [B] Sec. 2, pp. 3799-3800, applied to the
  opening phi). Slopes are weighted by phi, so the reconstruction is first order next to a closed interior face (ATHOS).
  At the end caps the slopes of the end cells use the mirror ghost cell of [LV] Sec. 7.3.3: zero slopes of rho, p, T, E;
  one-sided slope 2u/dx of u towards the wall. With the end cells at first order the face next to them would receive the cell
  average of u (about twice the centre value with mass injection or suction), and the open-face flux would compensate it
  with a pressure jump of order rho c du, giving a spurious extremum of the vapour temperature in the second and in the
  last-but-one cell; the ghost cell removes it.</p>
  <h4>Startup: cells behind the wall</h4>
  <p>As in [H], the cells behind the wall keep their equations and exchange mass and energy with the
  wick (kinetic theory); the walls only stop the axial flow. Exception (modelling choice of this component): where
  the wick is below <code>T_floor</code> (frozen or very cold) the vapour EOS block, clamped at 400 K, cannot
  represent the vapour, so the exchange is ramped off (<code>w_ex</code>, over <code>dT_exchange</code>) and the
  cell relaxes, with time constant <code>tau_relax</code>, to rest in saturation at T_floor. The mass and energy
  this adds (non-conservative) concern vapour at T_floor (~1e-8 kg/m3), a negligible inventory. Inactive length (condenser pool, L_ncg): face f opened by
  <code>w_(f-1) w_f (1 - f_pool,f)</code>, kinetic exchange weight <code>w_eff = w (1 - f_pool)</code>; the inactive
  part exchanges through <code>H_cap</code>.</p>
  <h4>startup = false</h4>
  <p>Every startup term is removed structurally (<code>startup</code> has Evaluate = true): w = w_ex = w_x = 1, phi = 1
  at the interior faces, f_pool = 0, no relaxation, no H_cap, a single dummy equilibrium EOS block with constant inputs
  (<code>nEq = 1</code>; Dymola does not support zero-sized component arrays), cell
  pressure at the end caps, floors 1e-6 of the operating state, min = 400 K on T, T_int, T_l. For a uniform section the
  equations are those of the core without startup. Per-cell diameters
  (quasi-1D) are accepted in both modes; see VaporCore2Eqs.</p>
  <h4>Known limitations of the startup (from [H])</h4>
  <ul>
    <li>latent heat of fusion neglected;</li>
    <li>the wall may make the vapour front slower than in reality (a real front is diffuse);</li>
    <li>during the startup the wet point of the capillary limit is anchored at the end of the open region (L_open), see PartialHeatPipe.</li>
  </ul>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
<tr><td valign=\"top\">[B]</td>
    <td valign=\"top\">R.A. Berry, R. Saurel, O. Le Metayer, <em>The Discrete Equation Method (DEM) for Fully Compressible, Two-Phase Flows in Ducts of Spatially Varying Cross-Section</em>, Nuclear Engineering and Design 240(11) (2010) 3797-3818. <a href=\"https://doi.org/10.1016/j.nucengdes.2010.08.003\">doi:10.1016/j.nucengdes.2010.08.003</a></td></tr>
<tr><td valign=\"top\">[CF]</td>
    <td valign=\"top\">Y. Cao, A. Faghri, <em>A numerical analysis of high-temperature heat pipe startup from the frozen state</em>, Journal of Heat Transfer 115(1) (1993) 247-254. <a href=\"https://doi.org/10.1115/1.2910657\">doi:10.1115/1.2910657</a></td></tr>
<tr><td valign=\"top\">[Sv]</td>
    <td valign=\"top\">R.A. Svehla, <em>Estimated Viscosities and Thermal Conductivities of Gases at High Temperatures</em>, NASA TR R-132, 1962.</td></tr>
<tr><td valign=\"top\">[LV]</td>
    <td valign=\"top\">R.J. LeVeque, <em>Finite Volume Methods for Hyperbolic Problems</em>, Cambridge University Press, 2002. <a href=\"https://doi.org/10.1017/CBO9780511791253\">doi:10.1017/CBO9780511791253</a></td></tr>
<tr><td valign=\"top\">[FS]</td>
    <td valign=\"top\">D. Furfaro, R. Saurel, <em>A simple HLLC-type Riemann solver for compressible non-equilibrium two-phase flows</em>, Computers &amp; Fluids 111 (2015) 159-178. <a href=\"https://doi.org/10.1016/j.compfluid.2015.01.016\">doi:10.1016/j.compfluid.2015.01.016</a></td></tr>
<tr><td valign=\"top\">[F]</td>
    <td valign=\"top\">A. Faghri, <em>Heat Pipe Science and Technology</em>, 2nd ed., Global Digital Press, 2016.</td></tr>
</table>
</html>"));
      end VaporCore3Eqs;
      annotation (Documentation(info="<html>
<p>Parts of the liquid-conduction, vapour-flow heat pipes [H]:
<a href=\"modelica://ATHOS.Components.Parts.WickConduction2D\">WickConduction2D</a> (2D conduction in wick, annulus and
cladding), <a href=\"modelica://ATHOS.Components.Parts.VaporCore2Eqs\">VaporCore2Eqs</a> (saturated vapour) and
<a href=\"modelica://ATHOS.Components.Parts.VaporCore3Eqs\">VaporCore3Eqs</a> (compressible vapour).</p>
<h4>Coupling between the wall and a vapour core</h4>
<p>One connector element per axial cell j:</p>
<ul>
<li><code>InterfacePort[j]</code> (heat port): T = l<sub>T</sub>, liquid temperature at the wick inner surface;
Q_flow = q<sub>int,l</sub> A' dx, conductive heat from the interface into the liquid (positive into the wall, i.e. on
condensation);</li>
<li><code>q_prime_adv[j]</code> (real signal): -Gamma<sub>int</sub> A' E<sub>l</sub> [W/m], energy carried by the liquid
that crosses the interface, from the vapour core to the wall.</li>
</ul>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
</table>
</html>"));
    end Parts;

    package ResistanceNetwork
      "Steady radial resistance-network heat pipe (lowest fidelity)"
      extends Modelica.Icons.Package;

      model HeatPipeResistanceNetwork
        "Heat pipe as a steady radial thermal-resistance network"
        extends ATHOS.Components.BaseClasses.PartialGeometry;

        import SI = Modelica.Units.SI;
        import Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_a;
        import Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_b;

        replaceable package Medium = ATHOS.Media.Sodium               "Working fluid"
          annotation (choicesAllMatching=true);

        parameter Integer n_HP = 1 "Number of parallel heat pipes";
        parameter SI.Temperature Top(displayUnit="K") = 800 "Guess operating temperature (start values)";
        parameter SI.Acceleration g_x = 0
          "Gravitational acceleration in axial direction (analytic capillary limit only)";

        // --- Wick (same record as the LCVF heat pipes) ---
        parameter ATHOS.Wicks.WickGeometry wick(
          wickType=ATHOS.Wicks.WickType.Annular,
          R_i=Rwick_i,
          R_wick_o=Rwick_o,
          R_clad_i=Rclad_i,
          porosity_screen=0.70,
          K_screen=1e-10,
          poreRadiusDefinition=ATHOS.Wicks.PoreRadiusDefinition.UserDefined,
          r_eff_user=20e-6) "Capillary structure"
          annotation (choicesAllMatching=true, Dialog(group="Wick"));
        parameter ATHOS.Wicks.ConductivityModel conductivityModel=ATHOS.Wicks.ConductivityModel.Parallel
          "Closure for the effective conductivity of the liquid-saturated wick (Parallel = eps k_l + (1 - eps) k_w)"
          annotation (Dialog(group="Wick"));

        // --- Solid materials (same options as the LCVF heat pipes; heat capacities are not needed) ---
        parameter SI.ThermalConductivity kclad = 100 "Cladding conductivity (if not useCladMaterial)"
          annotation (Dialog(group="Solid materials"));
        parameter SI.ThermalConductivity kwick = 100 "Wick solid conductivity (if not useWickMaterial)"
          annotation (Dialog(group="Solid materials"));
        parameter Boolean useCladMaterial = false
          "true: cladding conductivity from CladMaterial at the local temperature; false: kclad"
          annotation (Evaluate=true, Dialog(group="Solid materials"));
        replaceable package CladMaterial = ATHOS.Media.Solids.TZM
          constrainedby ATHOS.Media.Solids.PartialSolidMaterial               "Cladding material (used if useCladMaterial)"
          annotation (choicesAllMatching=true, Dialog(group="Solid materials", enable=useCladMaterial));
        parameter Boolean useWickMaterial = false
          "true: conductivity of the wick solid from WickMaterial at the local temperature; false: kwick"
          annotation (Evaluate=true, Dialog(group="Solid materials"));
        replaceable package WickMaterial = ATHOS.Media.Solids.TZM
          constrainedby ATHOS.Media.Solids.PartialSolidMaterial               "Wick solid material (used if useWickMaterial)"
          annotation (choicesAllMatching=true, Dialog(group="Solid materials", enable=useWickMaterial));

        // --- Analytic operating limits, evaluated at the vapour temperature ---
        parameter ATHOS.OperatingLimits.EntrainmentClosure entrainmentClosure=ATHOS.OperatingLimits.EntrainmentClosure.Chi
          "Closure of the entrainment limit"
          annotation (Evaluate=true, Dialog(tab="Operating limits"));
        parameter SI.Radius r_nucl = 2.54e-7 "Nucleation radius of the boiling limit ([P94])"
          annotation (Dialog(tab="Operating limits"));
        parameter Real AR_profile = 0 "Velocity-profile factor of the capillary limit (0 = linear form of [C])"
          annotation (Dialog(tab="Operating limits"));

        // --- Ports (same placement as BaseClasses.PartialHeatPipe) ---
        HeatPort_a EvaporatorPort[n_ev] "Distributed thermal port along the evaporator (outer surface)"
          annotation (Placement(transformation(extent={{-182,84},{-166,100}}), iconTransformation(extent={{-182,84},{-166,100}})));
        HeatPort_b CondenserPort[n_con] "Distributed thermal port along the condenser (outer surface)"
          annotation (Placement(transformation(extent={{166,-98},{182,-82}}), iconTransformation(extent={{166,-98},{182,-82}})));
        HeatPort_a AdiabaticPort[n_ad] "Distributed thermal port along the adiabatic section; unconnected is adiabatic"
          annotation (Placement(transformation(extent={{-8,84},{8,100}}), iconTransformation(extent={{-8,84},{8,100}})));

        // --- Unknowns ---
        SI.Temperature T_v(start=Top, nominal=Top, displayUnit="K") "Temperature of the isothermal vapour node";
        SI.Temperature T_o[n](each start=Top, each nominal=Top, each displayUnit="K") "Outer surface temperature (ports)";
        SI.Temperature T_ci[n](each start=Top, each nominal=Top) "Temperature at the inner surface of the cladding";
        SI.Temperature T_wo[n](each start=Top, each nominal=Top) "Temperature at the outer surface of the wick";
        SI.HeatFlowRate Q[n] "Radial heat flow of each cell, positive from the surface into the heat pipe (all n_HP pipes)";
        SI.ThermalConductivity k_clad[n] "Cladding conductivity";
        SI.ThermalConductivity k_gap[n] "Liquid conductivity in the annulus";
        SI.ThermalConductivity k_wick[n] "Effective conductivity of the liquid-saturated wick";
        SI.ThermalResistance R_clad[n] "Radial resistance of the cladding";
        SI.ThermalResistance R_gap[n] "Radial resistance of the liquid annulus";
        SI.ThermalResistance R_wick[n] "Radial resistance of the wick";

        // --- Results ---
        SI.Temperature T[n] = fill(T_v, n) "Vapour temperature along the pipe (uniform), for post-processing";
        SI.HeatFlowRate Q_flow_in = sum(EvaporatorPort.Q_flow)
          "Heat through the evaporator ports, all n_HP pipes (positive into the heat pipe)";
        SI.HeatFlowRate Q_flow_out = sum(CondenserPort.Q_flow)
          "Heat through the condenser ports, all n_HP pipes (negative when heat is rejected)";
        SI.ThermalResistance R_ev = 1/sum(1/(R_clad[j] + R_gap[j] + R_wick[j]) for j in 1:n_ev)
          "Equivalent radial resistance of the evaporator (cells in parallel)";
        SI.ThermalResistance R_con = 1/sum(1/(R_clad[j] + R_gap[j] + R_wick[j]) for j in n_ev + n_ad + 1:n)
          "Equivalent radial resistance of the condenser (cells in parallel)";
        SI.ThermalResistance Req = R_ev + R_con "Total resistance evaporator surface -> condenser surface";
        SI.Temperature T_surf_ev = sum(T_o[1:n_ev])/n_ev "Mean outer surface temperature of the evaporator";
        SI.Temperature T_surf_con = sum(T_o[n_ev + n_ad + 1:n])/n_con "Mean outer surface temperature of the condenser";

        // --- Analytic operating limits at T_v (the network cannot resolve any limit) ---
        SI.SurfaceTension sigma_v = Medium.SurfaceTension_fun(T_v) "Surface tension at T_v";
        SI.Density rho_v = Medium.VaporDensity_fun(T_v) "Vapour density at T_v";
        SI.SpecificEnthalpy h_lv = Medium.VaporEnthalpy_fun(T_v) - Medium.LiquidEnthalpy_fun(T_v) "Latent heat at T_v";
        SI.Power Q_capillary = n_HP*ATHOS.OperatingLimits.Analytic.capillary(
          sigma_v, wick.r_eff, Medium.LiquidDensity_fun(T_v), Medium.LiquidViscosity_fun(T_v), wick.AK_liquid, h_lv,
          rho_v, Medium.VaporViscosity_fun(T_v), Av, Lev, Lad, Lcon, g_x, AR_profile) "Capillary limit";
        SI.Power Q_sonic = n_HP*ATHOS.OperatingLimits.Analytic.sonicLevy(
          Av, rho_v, h_lv, Medium.VaporSoundSpeed_fun(T_v), 5.0/3.0) "Sonic limit (Levy)";
        SI.Power Q_entrainment = n_HP*ATHOS.OperatingLimits.Analytic.entrainment(
          Av, h_lv, sigma_v, rho_v, wick, entrainmentClosure) "Entrainment limit";
        SI.Power Q_viscous = n_HP*ATHOS.OperatingLimits.Analytic.viscous(
          Av, Rwick_i, h_lv, rho_v, Medium.SaturationPressure_fun(T_v), Medium.VaporViscosity_fun(T_v), Lad + (Lev + Lcon)/2)
          "Viscous limit (Busse)";
        SI.Power Q_boiling = n_HP*ATHOS.OperatingLimits.Analytic.boiling(
          Lev, ATHOS.Wicks.wickConductivity(              wick, Medium.LiquidThermalConductivity_fun(T_v),
          if useWickMaterial then WickMaterial.thermalConductivity(T_v) else kwick, conductivityModel),
          T_v, sigma_v, h_lv, rho_v, Rclad_i, Rwick_i, r_nucl, wick.r_eff) "Boiling limit";
        SI.Power Q_limit = min({Q_capillary, Q_sonic, Q_entrainment, Q_viscous, Q_boiling}) "Lowest analytic limit";
        Real limitMargin = noEvent(if Q_limit > 0 then 1 - Q_flow_in/Q_limit else -1)
          "1 - Q_flow_in/Q_limit: negative means an analytic limit is exceeded; -1 when Q_limit = 0 (e.g. capillary limit
     under an adverse elevation)";

      equation
        assert(uniformSection, "HeatPipeResistanceNetwork: only the uniform section (scalar diameters) is supported");
        // --- Consistency checks of the wick record (as in BaseClasses.PartialHeatPipe) ---
        assert(wick.r_eff > 0 and wick.A_liquid > 0 and wick.AK_liquid > 0,
          "HeatPipeResistanceNetwork: the wick record has a non-positive r_eff, A_liquid or AK_liquid.");
        assert((wick.wickType <> ATHOS.Wicks.WickType.ScreenCoveredGrooves and
          wick.wickType <> ATHOS.Wicks.WickType.OpenGrooves) or
          (wick.N_g >= 1 and wick.W_groove > 0 and wick.t_screen + wick.D_groove <= (Rwick_o - Rwick_i)*(1 + 1e-9)),
          "HeatPipeResistanceNetwork: the grooved wick is not valid: N_g < 1, W_groove = pitch - t_land not positive, or t_screen + D_groove
     exceeds Rwick_o - Rwick_i.");

        for j in 1:n loop
          // Conductivities at the mean temperature of each layer
          k_clad[j] = if useCladMaterial then CladMaterial.thermalConductivity(0.5*(T_o[j] + T_ci[j])) else kclad;
          k_gap[j] = Medium.LiquidThermalConductivity_fun(0.5*(T_ci[j] + T_wo[j]));
          k_wick[j] = ATHOS.Wicks.wickConductivity(
                  wick,
                  Medium.LiquidThermalConductivity_fun(0.5*(T_wo[j] + T_v)),
                  if useWickMaterial then WickMaterial.thermalConductivity(0.5*
              (T_wo[j] + T_v)) else kwick,
                  conductivityModel);
          // Cylindrical shells of length dx[j], n_HP pipes in parallel (zero thickness gives zero resistance)
          R_clad[j] = Modelica.Math.log(Rclad_o/Rclad_i)/(2*pi*k_clad[j]*dx[j]*n_HP);
          R_gap[j] = Modelica.Math.log(Rclad_i/Rwick_o)/(2*pi*k_gap[j]*dx[j]*n_HP);
          R_wick[j] = Modelica.Math.log(Rwick_o/Rwick_i)/(2*pi*k_wick[j]*dx[j]*n_HP);
          // Series path surface -> vapour, written as dT = R*Q so that a zero resistance is allowed
          T_o[j] - T_ci[j] = R_clad[j]*Q[j];
          T_ci[j] - T_wo[j] = R_gap[j]*Q[j];
          T_wo[j] - T_v = R_wick[j]*Q[j];
        end for;

        // Ports
        for j in 1:n_ev loop
          EvaporatorPort[j].T = T_o[j];
          EvaporatorPort[j].Q_flow = Q[j];
        end for;
        for j in 1:n_ad loop
          AdiabaticPort[j].T = T_o[n_ev + j];
          AdiabaticPort[j].Q_flow = Q[n_ev + j];
        end for;
        for j in 1:n_con loop
          CondenserPort[j].T = T_o[n_ev + n_ad + j];
          CondenserPort[j].Q_flow = Q[n_ev + n_ad + j];
        end for;

        // Isothermal vapour node without storage: what enters leaves
        sum(Q) = 0;

        annotation (
          Icon(coordinateSystem(grid={2,2}, extent={{-160,-100},{160,100}}), graphics={
              Text(extent={{-130,140},{142,106}}, textString="%name", textColor={0,0,255}),
              Rectangle(extent={{-184,102},{-164,82}}, lineColor={0,0,0}, lineThickness=1),
              Line(points={{-164,92},{-112,92}}, color={0,0,0}, thickness=1),
              Line(points={{112,-90},{164,-90}}, color={0,0,0}, thickness=1),
              Rectangle(extent={{164,-80},{184,-100}}, lineColor={0,0,0}, lineThickness=1),
              Rectangle(extent={{-112,60},{112,-60}}, lineColor={0,0,0}, fillColor={192,192,192},
                fillPattern=FillPattern.Forward),
              Line(points={{-112,92},{-112,60}}, color={0,0,0}, thickness=1),
              Line(points={{112,-60},{112,-90}}, color={0,0,0}, thickness=1),
              Line(points={{-96,0},{-64,0},{-56,30},{-40,-30},{-24,30},{-8,-30},{8,30},{24,-30},{40,30},{56,-30},{64,0},{96,0}},
                color={28,108,200}, thickness=1)}),
          Diagram(coordinateSystem(grid={2,2}, extent={{-160,-100},{160,100}})),
          Documentation(info="<html>
<p>Lowest-fidelity heat pipe of the library ([ATHOS], Sec. \"Radial thermal resistance network model\"). Assumptions:
steady state (no heat capacity), fully active and isothermal vapour (no vapour resistance), no axial conduction in
cladding, annulus and wick, no liquid advection. In each axial cell of the common mesh (PartialGeometry) the heat
flows radially through three cylindrical shells in series,</p>
<p>R = ln(r_out/r_in)/(2 &pi; k(T) dx n_HP),</p>
<p>cladding (Rclad_i..Rclad_o, kclad or CladMaterial), liquid annulus (Rwick_o..Rclad_i, liquid conductivity) and
liquid-saturated wick (Rwick_i..Rwick_o, Wicks.wickConductivity with the same wick record and conductivityModel as
the LCVF heat pipes), each conductivity at the mean temperature of its layer. All cells end on one vapour node T_v,
fixed by sum(Q) = 0. With uniform heating and cooling R_ev + R_con is the R_tot of [ATHOS]; the distributed ports
also take non-uniform profiles. Ports, wick record, solid options and mesh are those of BaseClasses.PartialHeatPipe,
so the network can replace an LCVF heat pipe in a bench (T and T_o are available; there is no wall.T2D).</p>
<p>Operating limits: none is resolved, so all are evaluated with OperatingLimits.Analytic at T_v (capillary with
gravity g_x, sonic Levy [C72], entrainment with the length of the wick record, viscous, boiling); Q_limit is the lowest
and limitMargin = 1 - Q_flow_in/Q_limit (-1 when Q_limit = 0).</p>
<p>Differences from ATHOS 1.0: distributed ports on the axial mesh instead of one lumped
evaporator and condenser element (identical for uniform conditions with uniform properties); wick conductivity from
the library closures (Parallel by default, as written in [ATHOS]). ATHOS 1.0 used
k_l [2 + k_l/k_w - 2 eps (1 - k_l/k_w)]/[2 + k_l/k_w + eps (1 - k_l/k_w)], which does not tend to k_l for eps = 1
nor to k_w for eps = 0 (the Maxwell form has k_w as prefactor).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[ATHOS]</td>
    <td valign=\"top\">L. Tutolo, R. Boccelli, S. Lorenzi, <em>A Multi-Fidelity Object-Oriented Modelica Library for Liquid-Metal Heat Pipes in Space Nuclear Systems</em>, Nuclear Engineering and Design, submitted (under review).</td></tr>
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
<tr><td valign=\"top\">[C]</td>
    <td valign=\"top\">S.W. Chi, <em>Heat Pipe Theory and Practice: A Sourcebook</em>, Hemisphere, Washington, 1976.</td></tr>
<tr><td valign=\"top\">[P94]</td>
    <td valign=\"top\">G.P. Peterson, <em>An Introduction to Heat Pipes: Modeling, Testing, and Applications</em>, Wiley, New York, 1994.</td></tr>
</table>
</html>"));
      end HeatPipeResistanceNetwork;
      annotation (Documentation(info="<html>
<p>Lowest-fidelity heat pipe: <a href=\"modelica://ATHOS.Components.ResistanceNetwork.HeatPipeResistanceNetwork\">HeatPipeResistanceNetwork</a>,
a steady radial network of thermal resistances with an isothermal vapour node.</p>
</html>"));
    end ResistanceNetwork;

    package Conduction
      "Conduction-based heat pipe for the frozen startup"
      extends Modelica.Icons.Package;

      model HeatPipeConduction2D
        "Conduction-based heat pipe: 2D conduction with melting, vapour as an effective conductor"
        extends ATHOS.Components.BaseClasses.PartialGeometry;

        import SI = Modelica.Units.SI;
        import Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_a;
        import Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_b;

        replaceable package Medium = ATHOS.Media.Sodium               "Working fluid"
          annotation (choicesAllMatching=true);

        constant Real k_B = 1.3806488e-23 "Boltzmann constant [J/K]";

        parameter Integer n_HP = 1 "Number of parallel heat pipes (the ports carry the heat of all of them)";
        parameter SI.Temperature T_nominal(displayUnit="K") = 700 "Temperature scale of the nominal attributes";
        parameter SI.Acceleration g_x = 0 "Gravitational acceleration in axial direction (analytic capillary limit only)";

        // --- Wick (same record as the other heat pipes; the conduction model uses the porosity) ---
        parameter ATHOS.Wicks.WickGeometry wick(
          wickType=ATHOS.Wicks.WickType.Annular,
          R_i=Rwick_i,
          R_wick_o=Rwick_o,
          R_clad_i=Rclad_i,
          porosity_screen=0.70,
          K_screen=1e-10,
          poreRadiusDefinition=ATHOS.Wicks.PoreRadiusDefinition.UserDefined,
          r_eff_user=20e-6) "Capillary structure"
          annotation (choicesAllMatching=true, Dialog(group="Wick"));
        parameter ATHOS.Wicks.ConductivityModel conductivityModel=ATHOS.Wicks.ConductivityModel.Parallel
          "Closure for the conductivity of the wick layer (Parallel = [Y25] Eqs. 30-31)"
          annotation (Dialog(group="Wick"));

        // --- Radial mesh (faces on the material interfaces) ---
        parameter Integer nR_wick(min=1) = 4 "Radial cells in the wick (Rwick_i .. Rwick_o)"
          annotation (Dialog(group="Mesh: radial cells"));
        parameter Integer nR_gap(min=0) = 2 "Radial cells in the liquid annulus (Rwick_o .. Rclad_i); 0 if no annulus"
          annotation (Dialog(group="Mesh: radial cells"));
        parameter Integer nR_clad(min=0) = 0 "Radial cells in the cladding (Rclad_i .. Rclad_o); 0 if Dclad_o = Dclad_i"
          annotation (Dialog(group="Mesh: radial cells"));
        final parameter Integer nRs = nR_wick + nR_gap + nR_clad "Radial cells of the solid/liquid domain";

        // --- Solid materials (same options as the other heat pipes) ---
        parameter SI.ThermalConductivity kclad = 100 annotation (Dialog(group="Solid materials"));
        parameter SI.SpecificHeatCapacity cclad = 500 annotation (Dialog(group="Solid materials"));
        parameter SI.Density rhoclad = 1000 annotation (Dialog(group="Solid materials"));
        parameter SI.ThermalConductivity kwick = 100 annotation (Dialog(group="Solid materials"));
        parameter SI.SpecificHeatCapacity cwick = 500 annotation (Dialog(group="Solid materials"));
        parameter SI.Density rhowick = 1000 annotation (Dialog(group="Solid materials"));
        parameter Boolean useCladMaterial = false
          "true: cladding k and cp from CladMaterial at the local temperature (rho at T_start); false: constants"
          annotation (Evaluate=true, Dialog(group="Solid materials"));
        replaceable package CladMaterial = ATHOS.Media.Solids.TZM
          constrainedby ATHOS.Media.Solids.PartialSolidMaterial               "Cladding material (used if useCladMaterial)"
          annotation (choicesAllMatching=true, Dialog(group="Solid materials", enable=useCladMaterial));
        parameter Boolean useWickMaterial = false
          "true: k and cp of the wick solid from WickMaterial at the local temperature (rho at T_start); false: constants"
          annotation (Evaluate=true, Dialog(group="Solid materials"));
        replaceable package WickMaterial = ATHOS.Media.Solids.TZM
          constrainedby ATHOS.Media.Solids.PartialSolidMaterial               "Wick solid material (used if useWickMaterial)"
          annotation (choicesAllMatching=true, Dialog(group="Solid materials", enable=useWickMaterial));

        // --- Phase change and vapour core ---
        parameter SI.TemperatureDifference dT_melt(min=1e-3) = 5
          "Half-width of the mushy interval. The total latent energy does not depend on it; a larger value smears the
     front and helps the integrator (peak rho*cp 21.5x the liquid value at 1 K, 5.1x at 5 K, 3.0x at 10 K)"
          annotation (Dialog(group="Phase change and vapour core"));
        parameter SI.ThermalConductivity k_vapour_min = 0.02
          "Lower bound of k_eff,v, the molecular conductivity of the metal vapour: keeps the quasi-steady vapour balance
     non-degenerate in the frozen region"
          annotation (Dialog(group="Phase change and vapour core"));
        parameter SI.SpecificEnthalpy h_ref = 0
          "Reference enthalpy subtracted from h_l and h_v in k_eff,v (the derivation sets an arbitrary constant to zero,
     so k_eff,v inherits the datum of the property fits: keep 0 to use the Medium datum, check it when changing fluid)"
          annotation (Dialog(group="Phase change and vapour core"));
        parameter Real gradT_min(unit="K/m", min=Modelica.Constants.eps) = 1e-3
          "Floor of |grad T_v| in the sonic cap (regularization only)"
          annotation (Dialog(group="Phase change and vapour core"));

        // --- Analytic operating limits (alarm thresholds) ---
        parameter ATHOS.OperatingLimits.EntrainmentClosure entrainmentClosure=ATHOS.OperatingLimits.EntrainmentClosure.Chi
          "Closure of the entrainment limit"
          annotation (Evaluate=true, Dialog(tab="Operating limits"));
        parameter SI.Radius r_nucl = 2.54e-7 "Nucleation radius of the boiling limit ([P94])"
          annotation (Dialog(tab="Operating limits"));

        // --- Initialization ---
        parameter Boolean steadyState_init = false
          "true: der(T_s) = 0 at t = 0 (T_start is the initial guess); false: uniform T_start (frozen startup)"
          annotation (Evaluate=true, Dialog(group="Initialization"));
        parameter SI.Temperature T_start(displayUnit="K") = 300 "Uniform initial temperature (initial guess if steady)"
          annotation (Dialog(group="Initialization"));

        // --- Radial geometry ---
        final parameter SI.Length t_wick = Rwick_o - Rwick_i;
        final parameter SI.Length t_gap = Rclad_i - Rwick_o;
        final parameter SI.Length t_clad = Rclad_o - Rclad_i;
        final parameter SI.Radius dr_wick = t_wick/max(nR_wick, 1);
        final parameter SI.Radius dr_gap = t_gap/max(nR_gap, 1);
        final parameter SI.Radius dr_clad = t_clad/max(nR_clad, 1);
        final parameter SI.Radius r_face[nRs + 1] = {if i <= nR_wick then Rwick_i + (i - 1)*dr_wick
                                                     elseif i <= nR_wick + nR_gap then Rwick_o + (i - 1 - nR_wick)*dr_gap
                                                     else Rclad_i + (i - 1 - nR_wick - nR_gap)*dr_clad
                                                     for i in 1:nRs + 1} "Radial cell faces";
        final parameter SI.Radius r[nRs] = {(r_face[i] + r_face[i + 1])/2 for i in 1:nRs} "Radial cell centres";
        final parameter SI.Area A_z[nRs] = {pi*(r_face[i + 1]^2 - r_face[i]^2) for i in 1:nRs}
          "Axial conduction area of each radial ring";
        final parameter SI.Volume V[nRs, n] = {{A_z[i]*dx[j] for j in 1:n} for i in 1:nRs} "Cell volumes";
        final parameter SI.Area A_lat[n] = {2*pi*r_face[nRs + 1]*dx[j] for j in 1:n} "Outer lateral area of each cell";
        final parameter SI.Area A_lat_ev[n_ev] = A_lat[1:n_ev] "Outer lateral area of the evaporator cells";
        final parameter SI.Area A_lat_ad[n_ad] = A_lat[n_ev + 1:n_ev + n_ad] "Outer lateral area of the adiabatic cells";
        final parameter SI.Area A_lat_con[n_con] = A_lat[n_ev + n_ad + 1:n] "Outer lateral area of the condenser cells";

        // --- Zone composition: working-fluid volume fraction eps (wick), 1 (annulus), 0 (cladding) ---
        final parameter Integer zone[nRs] = {if i <= nR_wick then 1 elseif i <= nR_wick + nR_gap then 2 else 3 for i in 1:nRs}
          "1 wick, 2 liquid annulus, 3 cladding";
        final parameter Real f_Na[nRs] = {if zone[i] == 1 then wick.porosity elseif zone[i] == 2 then 1.0 else 0.0 for i in 1:nRs}
          "Working-fluid volume fraction";
        final parameter SI.Density rho_str[nRs] = {if zone[i] == 1 then (if useWickMaterial then WickMaterial.density(T_start) else rhowick)
                                                   elseif zone[i] == 2 then 0.0
                                                   else (if useCladMaterial then CladMaterial.density(T_start) else rhoclad) for i in 1:nRs}
          "Density of the structure";

        // --- Ports (same placement as BaseClasses.PartialHeatPipe), OUTER SURFACE temperature ---
        HeatPort_a EvaporatorPort[n_ev] "Distributed thermal port along the evaporator"
          annotation (Placement(transformation(extent={{-182,84},{-166,100}}), iconTransformation(extent={{-182,84},{-166,100}})));
        HeatPort_b CondenserPort[n_con] "Distributed thermal port along the condenser"
          annotation (Placement(transformation(extent={{166,-98},{182,-82}}), iconTransformation(extent={{166,-98},{182,-82}})));
        HeatPort_a AdiabaticPort[n_ad] "Distributed thermal port along the adiabatic section; unconnected is adiabatic"
          annotation (Placement(transformation(extent={{-8,84},{8,100}}), iconTransformation(extent={{-8,84},{8,100}})));

        // --- Vapour core (quasi-steady, one radial cell) ---
        SI.Temperature T_v[n](each start=T_start, each nominal=T_nominal, each displayUnit="K") "Vapour core temperature";
        SI.Pressure p_v[n](each nominal=1e3) "Saturation pressure at T_v";
        SI.Density rho_v[n] "Vapour density, ideal monatomic gas p/(Rg T)";
        SI.DynamicViscosity mu_v[n] "Vapour dynamic viscosity";
        SI.SpecificEnthalpy h_v[n] "Vapour specific enthalpy";
        SI.SpecificEnthalpy h_l[n] "Liquid specific enthalpy at T_v";
        SI.SpecificEnthalpy h_lv[n] "Latent heat of vaporization";
        Real D_tot[n](each unit="m2/s") "Dusty-gas total diffusivity (viscous + Knudsen)";
        SI.ThermalConductivity k_v_base[n](each nominal=1e2) "Effective vapour conductivity without cap ([Y25] Eqs. 22-23)";
        SI.ThermalConductivity k_v_limit[n](each nominal=1e2) "Sonic cap of k_eff,v ([Y25] Eq. 36)";
        SI.ThermalConductivity k_v[n](each start=k_vapour_min, each nominal=1e2) "Effective vapour conductivity used";
        Real gradT_v[n](each unit="K/m") "Magnitude of the axial vapour temperature gradient";
        SI.Power Q_sonic "Sonic limit at the evaporator end (Levy, OperatingLimits.Analytic.sonicLevy), per heat pipe";

        // --- Solid/liquid domain ---
        SI.Temperature T_s[nRs, n](each start=T_start, each nominal=T_nominal, each displayUnit="K")
          "Wick / liquid annulus / cladding temperature";
        Real g_melt[nRs, n] "Liquid fraction of the working fluid (0 frozen, 1 molten)";
        SI.ThermalConductivity k_fluid[nRs, n] "Conductivity of the working fluid, blended between solid and liquid";
        SI.ThermalConductivity k_str[nRs, n] "Conductivity of the structure (wick solid or cladding)";
        SI.SpecificHeatCapacity c_str[nRs, n] "Specific heat capacity of the structure";
        SI.ThermalConductivity k_s[nRs, n] "Cell conductivity";
        Real rho_c_eff[nRs, n](each unit="J/(m3.K)", each nominal=2e6) "Effective volumetric heat capacity, latent heat included";

        // --- Fluxes ---
        Real Phi_r[nRs + 1, n](each unit="W") "Radial heat flow across face i of cell j, +r (face 1: vapour -> wick)";
        Real Phi_z[nRs, n + 1](each unit="W") "Axial heat flow across face j of ring i, +x";
        Real Phi_zv[n + 1](each unit="W") "Axial heat flow in the vapour core";
        SI.ThermalConductivity k_z_face[nRs, n + 1] "Axial face conductivity of the solid domain (series)";
        SI.ThermalConductivity k_zv_face[n + 1] "Axial face conductivity of the vapour core (series)";

        // --- Boundary and results ---
        Real Q_ext[n](each unit="W/m") "External linear heat rate per heat pipe (positive into the heat pipe)";
        SI.Temperature T_o[n](each start=T_start, each nominal=T_nominal, each displayUnit="K")
          "Outer surface temperature (= temperature of the ports)";
        SI.Temperature T[n] = T_v "Vapour temperature (same name as in the other heat pipes)";
        SI.HeatFlowRate Q_flow_in = sum(EvaporatorPort.Q_flow)
          "Heat through the evaporator ports, all n_HP pipes (positive into the heat pipe)";
        SI.HeatFlowRate Q_flow_out = sum(CondenserPort.Q_flow)
          "Heat through the condenser ports, all n_HP pipes (negative when heat is rejected)";

        // --- Analytic operating limits at the evaporator-end vapour temperature (alarm thresholds) ---
        SI.SurfaceTension sigma_ev = Medium.SurfaceTension_fun(T_v[1]) "Surface tension at T_v[1]";
        SI.Power Q_capillary = n_HP*ATHOS.OperatingLimits.Analytic.capillary(
          sigma_ev, wick.r_eff, Medium.LiquidDensity_fun(T_v[1]), Medium.LiquidViscosity_fun(T_v[1]), wick.AK_liquid,
          h_lv[1], Medium.VaporDensity_fun(T_v[1]), mu_v[1], Av, Lev, Lad, Lcon, g_x, 0) "Capillary limit";
        SI.Power Q_entrainment = n_HP*ATHOS.OperatingLimits.Analytic.entrainment(
          Av, h_lv[1], sigma_ev, Medium.VaporDensity_fun(T_v[1]), wick, entrainmentClosure) "Entrainment limit";
        SI.Power Q_viscous = n_HP*ATHOS.OperatingLimits.Analytic.viscous(
          Av, Rwick_i, h_lv[1], Medium.VaporDensity_fun(T_v[1]), p_v[1], mu_v[1], Lad + (Lev + Lcon)/2)
          "Viscous limit (Busse)";
        SI.Power Q_boiling = n_HP*ATHOS.OperatingLimits.Analytic.boiling(
          Lev, ATHOS.Wicks.wickConductivity(              wick, Medium.LiquidThermalConductivity_fun(T_v[1]),
          if useWickMaterial then WickMaterial.thermalConductivity(T_v[1]) else kwick, conductivityModel),
          T_v[1], sigma_ev, h_lv[1], Medium.VaporDensity_fun(T_v[1]), Rclad_i, Rwick_i, r_nucl, wick.r_eff) "Boiling limit";
        SI.Power Q_limit = min({Q_capillary, n_HP*Q_sonic, Q_entrainment, Q_viscous, Q_boiling}) "Lowest limit";
        Real limitMargin = noEvent(if Q_limit > 0 then 1 - Q_flow_in/Q_limit else -1)
          "1 - Q_flow_in/Q_limit: negative means a limit is exceeded; -1 when Q_limit = 0 (e.g. capillary limit under an
     adverse elevation)";

      protected
        function meltFraction
          "Liquid fraction over the mushy interval (C2)"
          extends Modelica.Icons.Function;
          input SI.Temperature T "Temperature";
          input SI.Temperature Tm "Melting temperature";
          input SI.TemperatureDifference dTm "Half-width of the mushy interval";
          output Real g "Liquid fraction (0..1)";
        protected
          Real xi "Normalised temperature (T - Tm)/dTm";
        algorithm
          xi := (T - Tm)/dTm;
          if xi <= -1 then
            g := 0;
          elseif xi >= 1 then
            g := 1;
          else
            g := 0.5*(xi + 1 + sin(Modelica.Constants.pi*xi)/Modelica.Constants.pi);
          end if;
          annotation (smoothOrder=1,
            Documentation(info="<html>
<p>Returns the liquid fraction g = (xi + 1 + sin(pi xi)/pi)/2, xi = (T - T<sub>m</sub>)/dT<sub>m</sub>, for
|xi| &lt; 1 (0 below, 1 above): twice continuously differentiable, no events. The melting is spread over
[T<sub>m</sub> - dT<sub>m</sub>, T<sub>m</sub> + dT<sub>m</sub>] (equivalent heat capacity method, [Hs]).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[Hs]</td>
    <td valign=\"top\">J.S. Hsiao, <em>An efficient algorithm for finite-difference analyses of heat transfer with melting and solidification</em>, Numerical Heat Transfer 8(6) (1985) 653-666. <a href=\"https://doi.org/10.1080/01495728508961877\">doi:10.1080/01495728508961877</a></td></tr>
</table>
</html>"));
        end meltFraction;

        function latentCapacity
          "Latent heat capacity of the mushy interval"
          extends Modelica.Icons.Function;
          input SI.Temperature T "Temperature";
          input SI.Temperature Tm "Melting temperature";
          input SI.TemperatureDifference dTm "Half-width of the mushy interval";
          input SI.SpecificEnthalpy H "Latent heat of fusion";
          output Real C(unit="J/(kg.K)") "H dg/dT";
        protected
          Real xi "Normalised temperature (T - Tm)/dTm";
        algorithm
          xi := (T - Tm)/dTm;
          if abs(xi) >= 1 then
            C := 0;
          else
            C := H/(2*dTm)*(1 + cos(Modelica.Constants.pi*xi));
          end if;
          annotation (smoothOrder=1,
            Documentation(info="<html>
<p>Returns H dg/dT, the exact derivative of
<a href=\"modelica://ATHOS.Components.Conduction.HeatPipeConduction2D.meltFraction\">meltFraction</a> times the latent
heat H: H/(2 dT<sub>m</sub>) (1 + cos(pi xi)) for |xi| &lt; 1. It is C1 and its integral over the interval is exactly
H.</p>
</html>"));
        end latentCapacity;

        function seriesFaceK
          "Series conductivity of the face between two cells"
          extends Modelica.Icons.Function;
          input SI.ThermalConductivity ka "Conductivity of cell a";
          input SI.ThermalConductivity kb "Conductivity of cell b";
          input SI.Length wa "Width of cell a";
          input SI.Length wb "Width of cell b";
          output SI.ThermalConductivity kf "Face conductivity";
        algorithm
          kf := (wa + wb)/(wa/ka + wb/kb);
          annotation (smoothOrder=1,
            Documentation(info="<html>
<p>Returns k<sub>f</sub> = (w<sub>a</sub> + w<sub>b</sub>)/(w<sub>a</sub>/k<sub>a</sub> + w<sub>b</sub>/k<sub>b</sub>), the conductivity of two layers of widths w<sub>a</sub>, w<sub>b</sub> in series (harmonic mean for equal widths).</p>
</html>"));
        end seriesFaceK;

      initial equation
        if steadyState_init then
          for j in 1:n loop
            for i in 1:nRs loop
              der(T_s[i, j]) = 0;
            end for;
          end for;
        else
          for j in 1:n loop
            for i in 1:nRs loop
              T_s[i, j] = T_start;
            end for;
          end for;
        end if;

      equation
        // --- Consistency checks ---
        assert(uniformSection, "HeatPipeConduction2D: only the uniform section (scalar diameters) is supported");
        assert(t_wick > 0, "HeatPipeConduction2D: the wick thickness must be positive (Dwick_o > Dwick_i)");
        assert(t_gap > -1e-12 and t_clad > -1e-12, "HeatPipeConduction2D: Dwick_o <= Dclad_i <= Dclad_o is required");
        assert((t_gap > 1e-9) == (nR_gap > 0),
          "HeatPipeConduction2D: nR_gap must be > 0 if and only if a liquid annulus exists (Dclad_i > Dwick_o)");
        assert((t_clad > 1e-9) == (nR_clad > 0),
          "HeatPipeConduction2D: nR_clad must be > 0 if and only if the cladding has a thickness (Dclad_o > Dclad_i)");
        assert(n >= 3, "HeatPipeConduction2D: at least 3 axial cells are required");
        // --- Consistency checks of the wick record (as in BaseClasses.PartialHeatPipe) ---
        assert(wick.r_eff > 0 and wick.A_liquid > 0 and wick.AK_liquid > 0,
          "HeatPipeConduction2D: the wick record has a non-positive r_eff, A_liquid or AK_liquid.");
        assert((wick.wickType <> ATHOS.Wicks.WickType.ScreenCoveredGrooves and
          wick.wickType <> ATHOS.Wicks.WickType.OpenGrooves) or
          (wick.N_g >= 1 and wick.W_groove > 0 and wick.t_screen + wick.D_groove <= (Rwick_o - Rwick_i)*(1 + 1e-9)),
          "HeatPipeConduction2D: the grooved wick is not valid: N_g < 1, W_groove = pitch - t_land not positive, or t_screen + D_groove
     exceeds Rwick_o - Rwick_i.");

        // --- Vapour core: properties and effective conductivity ---
        for j in 1:n loop
          p_v[j] = Medium.SaturationPressure_fun(T_v[j]);
          rho_v[j] = p_v[j]/(Medium.Rg*T_v[j]);
          mu_v[j] = noEvent(max(1e-7, Medium.VaporViscosity_fun(T_v[j])));
          h_v[j] = Medium.VaporEnthalpy_fun(T_v[j]);
          h_l[j] = Medium.LiquidEnthalpy_fun(T_v[j]);
          h_lv[j] = h_v[j] - h_l[j];

          // Dusty-gas diffusivity: viscous with 4 mu where phase change occurs, 8 mu in the adiabatic section
          // ([Y25] Eqs. 26-27), plus Knudsen (Eq. 28)
          D_tot[j] = (if j > n_ev and j <= n_ev + n_ad then Rwick_i^2/(8*mu_v[j])*p_v[j] else Rwick_i^2/(4*mu_v[j])*p_v[j])
                     + (2.0/3.0)*Rwick_i*sqrt(8*k_B*T_v[j]/(pi*Medium.m));

          // Effective conductivity: h_v in the adiabatic section (Eq. 23), h_l where phase change occurs (Eq. 22)
          k_v_base[j] = D_tot[j]*(if j > n_ev and j <= n_ev + n_ad then h_v[j] - h_ref else h_l[j] - h_ref)
                        *h_lv[j]*Medium.Mg*p_v[j]/(Medium.Rg*Medium.Na*k_B*T_v[j]^3);

          // Axial gradient: central difference over the true centre distance, one-sided at the caps
          gradT_v[j] = noEvent(abs(if j == 1 then (T_v[2] - T_v[1])/dist_x[2]
                                   elseif j == n then (T_v[n] - T_v[n - 1])/dist_x[n]
                                   else (T_v[j + 1] - T_v[j - 1])/(dist_x[j] + dist_x[j + 1])));

          // Sonic cap with the limit at the evaporator end ([Y25] Eq. 36: "evaluated at the evaporator inlet")
          k_v_limit[j] = Q_sonic/(Av*noEvent(max(gradT_v[j], gradT_min)));
          k_v[j] = noEvent(max(k_vapour_min, min(k_v_base[j], k_v_limit[j])));
        end for;
        // Levy at the closed end of the evaporator; rho_v c0 = sqrt(gamma rho_v p_v) for the ideal gas of the core
        Q_sonic = ATHOS.OperatingLimits.Analytic.sonicLevy(
                Av,
                rho_v[1],
                h_lv[1],
                sqrt(Medium.gamma*p_v[1]/rho_v[1]),
                Medium.gamma);

        // --- Solid/liquid domain: properties ---
        for j in 1:n loop
          for i in 1:nRs loop
            g_melt[i, j] = meltFraction(T_s[i, j], Medium.Tm, dT_melt);
            k_fluid[i, j] = Medium.k_solid + g_melt[i, j]*(Medium.LiquidThermalConductivity_fun(T_s[i, j]) - Medium.k_solid);
            k_str[i, j] = if zone[i] == 1 then (if useWickMaterial then WickMaterial.thermalConductivity(T_s[i, j]) else kwick)
                          elseif zone[i] == 3 then (if useCladMaterial then CladMaterial.thermalConductivity(T_s[i, j]) else kclad)
                          else 0;
            c_str[i, j] = if zone[i] == 1 then (if useWickMaterial then WickMaterial.specificHeatCapacity(T_s[i, j]) else cwick)
                          elseif zone[i] == 3 then (if useCladMaterial then CladMaterial.specificHeatCapacity(T_s[i, j]) else cclad)
                          else 0;
            // Wick: library closure (Parallel = [Y25] Eqs. 30-31); annulus: fluid; cladding: structure
            k_s[i, j] = if zone[i] == 1 then ATHOS.Wicks.wickConductivity(
                    wick,
                    k_fluid[i, j],
                    k_str[i, j],
                    conductivityModel) elseif zone[i] == 2 then k_fluid[i, j]
               else k_str[i, j];
            // Volumetric heat capacities averaged by VOLUME fractions, plus the latent heat of the working fluid
            rho_c_eff[i, j] = f_Na[i]*(Medium.rho_solid*Medium.c_solid
                                       + g_melt[i, j]*(Medium.LiquidDensity_fun(T_s[i, j])*Medium.LiquidHeatCapacity_fun(T_s[i, j])
                                                       - Medium.rho_solid*Medium.c_solid))
                              + (1 - f_Na[i])*rho_str[i]*c_str[i, j]
                              + f_Na[i]*Medium.LiquidDensity_fun(T_s[i, j])*latentCapacity(T_s[i, j], Medium.Tm, dT_melt, Medium.H_fus);
          end for;
        end for;

        // --- Axial face conductivities (series, weighted by the cell widths) ---
        k_zv_face[1] = k_v[1];
        for j in 2:n loop
          k_zv_face[j] = seriesFaceK(k_v[j - 1], k_v[j], dx[j - 1], dx[j]);
        end for;
        k_zv_face[n + 1] = k_v[n];
        for i in 1:nRs loop
          k_z_face[i, 1] = k_s[i, 1];
          for j in 2:n loop
            k_z_face[i, j] = seriesFaceK(k_s[i, j - 1], k_s[i, j], dx[j - 1], dx[j]);
          end for;
          k_z_face[i, n + 1] = k_s[i, n];
        end for;

        // --- Radial fluxes ---
        for j in 1:n loop
          // vapour -> first wick cell: solid-cylinder mean-to-surface resistance 1/(8 pi k) plus the log half cell
          Phi_r[1, j] = 2*pi*dx[j]*(T_v[j] - T_s[1, j])/(1/(4*k_v[j]) + Modelica.Math.log(r[1]/r_face[1])/k_s[1, j]);
          for i in 2:nRs loop
            Phi_r[i, j] = 2*pi*dx[j]*(T_s[i - 1, j] - T_s[i, j])
                          /(Modelica.Math.log(r_face[i]/r[i - 1])/k_s[i - 1, j] + Modelica.Math.log(r[i]/r_face[i])/k_s[i, j]);
          end for;
          Phi_r[nRs + 1, j] = -Q_ext[j]*dx[j];
          // outer surface temperature: cell centre plus the half-cell drop
          T_o[j] = T_s[nRs, j] + Q_ext[j]*Modelica.Math.log(r_face[nRs + 1]/r[nRs])/(2*pi*k_s[nRs, j]);
        end for;

        // --- Axial fluxes (adiabatic end caps) ---
        for i in 1:nRs loop
          Phi_z[i, 1] = 0;
          for j in 2:n loop
            Phi_z[i, j] = A_z[i]*k_z_face[i, j]*(T_s[i, j - 1] - T_s[i, j])/dist_x[j];
          end for;
          Phi_z[i, n + 1] = 0;
        end for;
        Phi_zv[1] = 0;
        for j in 2:n loop
          Phi_zv[j] = Av*k_zv_face[j]*(T_v[j - 1] - T_v[j])/dist_x[j];
        end for;
        Phi_zv[n + 1] = 0;

        // --- Energy balances: quasi-steady vapour core, transient solid domain ---
        for j in 1:n loop
          0 = Phi_zv[j] - Phi_zv[j + 1] - Phi_r[1, j];
        end for;
        for j in 1:n loop
          for i in 1:nRs loop
            rho_c_eff[i, j]*V[i, j]*der(T_s[i, j]) = Phi_r[i, j] - Phi_r[i + 1, j] + Phi_z[i, j] - Phi_z[i, j + 1];
          end for;
        end for;

        // --- Ports (outer surface) ---
        for j in 1:n_ev loop
          EvaporatorPort[j].T = T_o[j];
          Q_ext[j] = EvaporatorPort[j].Q_flow/(n_HP*dx[j]);
        end for;
        for j in 1:n_ad loop
          AdiabaticPort[j].T = T_o[n_ev + j];
          Q_ext[n_ev + j] = AdiabaticPort[j].Q_flow/(n_HP*dx[n_ev + j]);
        end for;
        for j in 1:n_con loop
          CondenserPort[j].T = T_o[n_ev + n_ad + j];
          Q_ext[n_ev + n_ad + j] = CondenserPort[j].Q_flow/(n_HP*dx[n_ev + n_ad + j]);
        end for;

        annotation (
          Icon(coordinateSystem(grid={2,2}, extent={{-160,-100},{160,100}}), graphics={
              Text(extent={{-130,140},{142,106}}, textString="%name", textColor={0,0,255}),
              Rectangle(extent={{-184,102},{-164,82}}, lineColor={0,0,0}, lineThickness=1),
              Line(points={{-164,92},{-112,92}}, color={0,0,0}, thickness=1),
              Line(points={{112,-90},{164,-90}}, color={0,0,0}, thickness=1),
              Rectangle(extent={{164,-80},{184,-100}}, lineColor={0,0,0}, lineThickness=1),
              Bitmap(extent={{-202,-84},{202,84}}, fileName=
                    "modelica://ATHOS/HP_Component_Image.svg")}),
          Diagram(coordinateSystem(grid={2,2}, extent={{-160,-100},{160,100}})),
          Documentation(info="<html>
<p>Conduction-based heat pipe of [ATHOS] (Sec. \"Two-dimensional conduction-based model\"), after [Y22] and [Y25]. The
cladding, liquid annulus and wick are a 2D axisymmetric finite-volume domain (zoned radial mesh, faces on the material
interfaces, logarithmic half-cell resistances; axial faces with the series conductivity on the common mesh of
PartialGeometry). The melting of the working fluid uses the equivalent heat capacity [Hs] with a C2 melt fraction and its
exact derivative as latent capacity (no state events). The vapour core is quasi-steady and conducts with the
effective conductivity of the Dusty-Gas Model,</p>
<p>k_eff,v = D h h_lv M_g p_sat/(R_g N_A k_B T^3), h = h_l in evaporator and condenser, h_v in the adiabatic section,</p>
<p>capped by the sonic limit k_eff,v &le; Q_sonic/(A_v |grad T_v|), with Q_sonic the Levy limit [C72]
(OperatingLimits.Analytic.sonicLevy) at the evaporator end cap, always. The other limits are not resolved: they are
evaluated with OperatingLimits.Analytic at T_v[1] as alarm thresholds (Q_limit, limitMargin).</p>
<p>Differences from ATHOS 1.0: geometry, axial mesh, wick record, solid
materials (Media.Solids packages instead of a linear k(T)), ports (also AdiabaticPort, n_HP) as the other heat pipes; ports
always at the outer surface; the sonic cap is always active and non-local; the wick conductivity uses Wicks.wickConductivity (Parallel by default, as in ATHOS 1.0); zero cladding
thickness allowed with nR_clad = 0; default solid properties as the other heat pipes (ATHOS 1.0: 8.119 W/(m K), 490
J/(kg K), 8000 kg/m3).</p>

<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[Y22]</td>
    <td valign=\"top\">J. Yoo, M. Song, S. Qin, P. Sabharwall, <em>A conduction-based heat-pipe model for analyzing the entire process of liquid-metal heat-pipe startup</em>, NURETH-19, 2022, INL/CON-21-63594.</td></tr>
<tr><td valign=\"top\">[Y25]</td>
    <td valign=\"top\">J. Yoo, M. Song, S. Qin, <em>Development of a conduction-based model for analyzing frozen startup of alkali-metal heat pipes</em>, Applied Thermal Engineering 278 (2025) 127475. <a href=\"https://doi.org/10.1016/j.applthermaleng.2025.127475\">doi:10.1016/j.applthermaleng.2025.127475</a></td></tr>
<tr><td valign=\"top\">[Hs]</td>
    <td valign=\"top\">J.S. Hsiao, <em>An efficient algorithm for finite-difference analyses of heat transfer with melting and solidification</em>, Numerical Heat Transfer 8(6) (1985) 653-666. <a href=\"https://doi.org/10.1080/01495728508961877\">doi:10.1080/01495728508961877</a></td></tr>
<tr><td valign=\"top\">[C72]</td>
    <td valign=\"top\">S.W. Chi, <em>Mathematical Modeling of High and Low Temperature Heat Pipes</em>, NASA CR-121963 (NTRS 19720018265), 1972.</td></tr>
<tr><td valign=\"top\">[ATHOS]</td>
    <td valign=\"top\">L. Tutolo, R. Boccelli, S. Lorenzi, <em>A Multi-Fidelity Object-Oriented Modelica Library for Liquid-Metal Heat Pipes in Space Nuclear Systems</em>, Nuclear Engineering and Design, submitted (under review).</td></tr>
<tr><td valign=\"top\">[P94]</td>
    <td valign=\"top\">G.P. Peterson, <em>An Introduction to Heat Pipes: Modeling, Testing, and Applications</em>, Wiley, New York, 1994.</td></tr>
</table>
</html>"));
      end HeatPipeConduction2D;
      annotation (Documentation(info="<html>
<p>Conduction-based heat pipe after [Y22], [Y25]:
<a href=\"modelica://ATHOS.Components.Conduction.HeatPipeConduction2D\">HeatPipeConduction2D</a>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[Y22]</td>
    <td valign=\"top\">J. Yoo, M. Song, S. Qin, P. Sabharwall, <em>A conduction-based heat-pipe model for analyzing the entire process of liquid-metal heat-pipe startup</em>, NURETH-19, 2022, INL/CON-21-63594.</td></tr>
<tr><td valign=\"top\">[Y25]</td>
    <td valign=\"top\">J. Yoo, M. Song, S. Qin, <em>Development of a conduction-based model for analyzing frozen startup of alkali-metal heat pipes</em>, Applied Thermal Engineering 278 (2025) 127475. <a href=\"https://doi.org/10.1016/j.applthermaleng.2025.127475\">doi:10.1016/j.applthermaleng.2025.127475</a></td></tr>
</table>
</html>"));
    end Conduction;

    package VaporSaturated2Eqs
      "Vapour-saturated 2-equation LCVF heat pipe"
      extends Modelica.Icons.Package;
       model HeatPipe2Eqs
        "Vapour-saturated 2-equation LCVF heat pipe (optional frozen startup)"
        extends ATHOS.Components.BaseClasses.PartialHeatPipe              (
          steadyState_init=not startup,
          limits(final soundSpeed=ATHOS.OperatingLimits.SoundSpeed.Saturated));

        import SI = Modelica.Units.SI;

        // --- Startup switch ---
        parameter Boolean startup = false
          "true: frozen startup (Knudsen-driven moving wall, T_floor, Riemann end walls; enables the Startup tab and the
     inactive length). Changes the default steadyState_init = false; set T_start to the initial temperature (e.g.
     300 K for a frozen start). false: equations of the plain saturated heat pipe"
          annotation (Evaluate=true, Dialog(group="Startup"), choices(checkBox=true));

        // --- Vapour-core options ---
        parameter Boolean interfacialMomentum = false
          "true: the vapour that condenses carries its axial momentum out of the vapour phase,
     S_mom = min(0, Gamma_s)*A'_int/Av*u (Gamma_s: condensation rate from the mass-flux divergence, smooth min).
     false (DEFAULT, as Sockeye): no interfacial momentum source, and
     the condenser gives back nearly the whole inertial pressure drop."
          annotation (Dialog(group="Vapour core"));
        parameter Boolean frictionOn = true "Enable friction in vapor phase"
          annotation (Dialog(group="Vapour core"));
        parameter Boolean secondOrder = true "true: MUSCL 2nd-order reconstruction; false: 1st-order (Godunov)"
          annotation (Dialog(tab="Discretization", group="Vapour scheme"));
        parameter SI.Velocity u_nom = 100 "Velocity scale used for nominal attributes"
          annotation (Dialog(tab="Advanced"));

        replaceable function numFlux = ATHOS.Components.Numerics.Saturated2Eqs.HLL_Flux
          constrainedby ATHOS.Components.Numerics.Saturated2Eqs.PartialNumFlux
          "Numerical flux for the 1D vapor equations, startup = false (default HLL; LLF_Flux is more dissipative)"
          annotation (choicesAllMatching=true, Dialog(tab="Discretization", group="Vapour scheme"));

        // --- Startup (see Parts.VaporCore2Eqs; used only with startup = true) ---
        parameter SI.Length sigma_coll(min=0) = 3.567e-10
          "Collision diameter of the working-fluid molecule (default: sodium, [Sv]; set it for another fluid)"
          annotation (Dialog(tab="Startup", enable=startup));
        parameter Real Kn_coeff = 1.051 "Coefficient of the mean free path ([CF])"
          annotation (Dialog(tab="Startup", enable=startup));
        parameter Real Kn_th = 1 "Continuum threshold: wall wherever Kn >= Kn_th. Default 1: upper bound of the vapour transport (transition band treated as continuum); Kn_th = 0.01 (conventional continuum limit, [H], [F]) is the lower bound"
          annotation (Dialog(tab="Startup", enable=startup));
        parameter Real r_Kn(min=1.0001) = 1.5 "Transition band: fully continuum for Kn <= Kn_th/r_Kn"
          annotation (Dialog(tab="Startup", enable=startup));
        parameter ATHOS.Components.Types.WallSwitching wallSwitching=ATHOS.Components.Types.WallSwitching.Hysteresis
          "Hysteresis (DEFAULT, binary wall as [H], one event per switch) or Smooth (C1 ramp; very slow face openings)"
          annotation (Evaluate=true, Dialog(tab="Startup", enable=startup));
        parameter SI.Temperature T_floor(displayUnit="K") = 450 "Lowest vapour temperature (well above Tm)"
          annotation (Dialog(tab="Startup", enable=startup));

        ATHOS.Components.Parts.VaporCore2Eqs vapour(
          redeclare final package Medium = Medium,
          redeclare final function numFlux = numFlux,
          final Dwick_i=Dwick_i,
          final Dwick_o=Dwick_o,
          final Dclad_i=Dclad_i,
          final Dclad_o=Dclad_o,
          final Dwick_i_x=Dwick_i_x,
          final Dwick_o_x=Dwick_o_x,
          final Dclad_i_x=Dclad_i_x,
          final Dclad_o_x=Dclad_o_x,
          final faceAreaMean=faceAreaMean,
          final Lev=Lev,
          final Lad=Lad,
          final Lcon=Lcon,
          final n_ev=n_ev,
          final n_ad=n_ad,
          final n_con=n_con,
          final Top=Top,
          final g_x=g_x,
          final wick=wick,
          final startup=startup,
          final interfacialMomentum=interfacialMomentum,
          final frictionOn=frictionOn,
          final secondOrder=secondOrder,
          final u_nom=u_nom,
          final SteadyState_init=steadyState_init,
          final T_start=T_start,
          final sigma_coll=sigma_coll,
          final Kn_coeff=Kn_coeff,
          final Kn_th=Kn_th,
          final r_Kn=r_Kn,
          final wallSwitching=wallSwitching,
          final T_floor=T_floor,
          f_dry=f_dry,
          L_inactive=L_inactive)
          "Saturated vapour core (startup logic with startup = true)"
          annotation (Placement(transformation(extent={{-60,30},{60,80}})));

        // --- Aliases of the vapour core (names kept for existing scripts) ---
        Real rhou[n](each unit="kg/(m2.s)") = vapour.rhou "Vapor momentum density rho*u";
        SI.MassFlowRate m[n] = vapour.m "Vapor mass flow rate";
        SI.SpecificEnthalpy h[n] = vapour.h "Vapor specific enthalpy";
        Real S_mom[n](each unit="N/m3") = vapour.S_mom "Interfacial momentum source";
        Real F_fric[n](each unit="N/m3") = vapour.F_fric "Viscous force density";
        Real q_int_l[n](each unit="W/m2") = vapour.q_int_l "Heat flux from interface to liquid";
        Real q_prime_adv[n](each unit="W/m") = vapour.q_prime_adv "Advective power per unit length";
        // --- Startup diagnostics (trivial without startup: w = 1, phi = 1 inside, regime = 2 above Tm) ---
        Real Kn[n] = vapour.Kn "Knudsen number";
        Real w[n] = vapour.w "Continuum activity (1 = continuum)";
        Real w_ex[n] = vapour.w_ex "Wick-exchange activity (0 = wick below T_floor)";
        Real phi[n + 1] = vapour.phi "Face opening (0 = wall)";
        Real regime[n] = vapour.regime "0 = wick frozen, 1 = rarefied/transition, 2 = continuum";
        Real continuumFraction = vapour.L_continuum/Lhp "Fraction of the length in the continuum regime";
        Real f_pool[n] = vapour.f_pool "Inactive (pool) fraction of each cell";

       equation
        connect(vapour.InterfacePort, wall.InterfacePort) annotation (Line(points={{0,30},{0,-30}}, color={191,0,0}));
        connect(vapour.q_prime_adv, wall.q_prime_adv) annotation (Line(points={{36,27.5},
                {36,-25}},                                                                          color={0,0,127}));
        T = vapour.T;
        rho = vapour.rho;
        u = vapour.u;
        p = vapour.p;
        Gamma_int = vapour.Gamma_int;
        L_open = vapour.L_open "Lhp without startup";
        assert(startup or (not poolModel and L_ncg <= 0),
          "HeatPipe2Eqs: the inactive length (poolModel, L_ncg) needs the moving-wall core: set startup = true (it also runs from a hot state)");

        annotation (Documentation(info="<html>
<p>Vapor-saturated 2-equation LCVF heat pipe, assembled from
  <code>Parts.WickConduction2D</code> (<code>wall</code>) and <code>Parts.VaporCore2Eqs</code>
  (<code>vapour</code>) on <code>BaseClasses.PartialHeatPipe</code> (geometry, wick, ports, capillary
  limit). The vapour equations with <code>startup = false</code> and <code>interfacialMomentum = true</code> are those
  of the 2-equation heat pipe of ATHOS 1.0 [ATHOS], apart from the form of the momentum sink (below); the interface with the wick follows [H] (advective
  source over wick and annulus, interface condition on the wick surface, see <code>Parts.WickConduction2D</code>). The
  frequently used variables keep the same names at the top level
  (T, p, rho, u, T2D, k2D, l_T, Q_ext, dp_*, ...), everything else is under <code>vapour.</code> and
  <code>wall.</code>.</p>

  <h4>Startup (<code>startup = true</code>)</h4>
  <p>The same component runs the frozen startup: the vapour core switches on the Knudsen-driven moving wall
  ([H] Sec. 2.2), the T_floor treatment of the cold cells and the Riemann end walls (parameters in the
  Startup tab, see <code>Parts.VaporCore2Eqs</code>); the inactive length (<code>poolModel</code>, <code>L_ncg</code>) is
  available only in this mode. The flag changes the default <code>steadyState_init = false</code> (it can be
  overridden; a hot start with steady initialization is allowed). The initial temperature is the user parameter
  <code>T_start</code> (default <code>Top</code>; e.g. 300 K for a frozen start); the vapour starts at
  <code>max(T_start, T_floor)</code>.
  Diagnostics at the top level: <code>Kn</code>, <code>w</code>, <code>w_ex</code>, <code>phi</code>,
  <code>regime</code>, <code>continuumFraction</code>, <code>f_pool</code>.</p>

  <h4>Variable cross-section</h4>
  <p>Per-cell diameters (<code>Dwick_i_x</code>, ...) are accepted with and without startup (quasi-1D core).</p>

  <h4>Interfacial momentum sink</h4>
  <p>Off by default (<code>interfacialMomentum = false</code>), as in Sockeye [H]: its vapour momentum equation
  ([H] Eq. 2) has no interfacial term, because the interface velocity is zero ([H] Eq. 11), so the condenser recovers
  the whole inertial pressure drop. With <code>interfacialMomentum = true</code> the momentum equation carries
  <code>S_mom = min(0, Gamma_int)*A'_int/Av*u</code>: zero while the liquid evaporates (it enters the vapour at rest),
  negative while it condenses (the vapour leaves carrying its axial momentum). The core evaluates it with the
  quasi-steady rate from the axial mass-flux divergence (equal to Gamma_int at steady state) and a smooth min of width
  1e-5 kg/(m2 s), both fixed: the kinetic Gamma_int and the kink of min make the integrator take much smaller
  steps at high power. It acts on the condenser pressure
  recovery, so it matters wherever the vapour inertial drop is a real share of the capillary budget.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
<tr><td valign=\"top\">[ATHOS]</td>
    <td valign=\"top\">L. Tutolo, R. Boccelli, S. Lorenzi, <em>A Multi-Fidelity Object-Oriented Modelica Library for Liquid-Metal Heat Pipes in Space Nuclear Systems</em>, Nuclear Engineering and Design, submitted (under review).</td></tr>
<tr><td valign=\"top\">[CF]</td>
    <td valign=\"top\">Y. Cao, A. Faghri, <em>A numerical analysis of high-temperature heat pipe startup from the frozen state</em>, Journal of Heat Transfer 115(1) (1993) 247-254. <a href=\"https://doi.org/10.1115/1.2910657\">doi:10.1115/1.2910657</a></td></tr>
<tr><td valign=\"top\">[F]</td>
    <td valign=\"top\">A. Faghri, <em>Heat Pipe Science and Technology</em>, 2nd ed., Global Digital Press, 2016.</td></tr>
<tr><td valign=\"top\">[Sv]</td>
    <td valign=\"top\">R.A. Svehla, <em>Estimated Viscosities and Thermal Conductivities of Gases at High Temperatures</em>, NASA TR R-132, 1962.</td></tr>
</table>
</html>"));
       end HeatPipe2Eqs;
      annotation (Documentation(info="<html>
<p><a href=\"modelica://ATHOS.Components.VaporSaturated2Eqs.HeatPipe2Eqs\">HeatPipe2Eqs</a>: liquid-conduction,
vapour-flow heat pipe with a saturated vapour core (mass and momentum).</p>
</html>"));
    end VaporSaturated2Eqs;

    package HighFidelity3Eqs
      "High-fidelity LCVF heat pipe with a compressible 3-equation vapour core"
      extends Modelica.Icons.Package;
      model HeatPipe3Eqs
        "Compressible 3-equation LCVF heat pipe after Sockeye (optional frozen startup)"
        extends ATHOS.Components.BaseClasses.PartialHeatPipe              (
          steadyState_init=not startup,
          eps_Edot=if startup then 1e-3 else 1e-9,
          limits(final soundSpeed=ATHOS.OperatingLimits.SoundSpeed.Frozen));

        import SI = Modelica.Units.SI;

        // --- Startup switch ---
        parameter Boolean startup = false
          "true: frozen startup (Knudsen-driven moving wall, T_floor, Riemann end walls; enables the Startup tab and the
     inactive length). Changes the defaults steadyState_init = false and eps_Edot = 1e-3 W; set T_start to the
     initial temperature (e.g. 300 K for a frozen start). false: equations of the plain compressible heat pipe"
          annotation (Evaluate=true, Dialog(group="Startup"), choices(checkBox=true));

        // --- Vapour-core options ---
        parameter Boolean frictionOn = true "Enable friction in vapor phase"
          annotation (Dialog(group="Vapour core"));
        parameter Boolean secondOrder = true "true: MUSCL 2nd-order reconstruction; false: 1st-order (Godunov) reconstruction"
          annotation (Dialog(tab="Discretization", group="Vapour scheme"));
        parameter SI.Velocity u_nom = 100 "Velocity scale used for nominal attributes"
          annotation (Dialog(tab="Advanced"));

        replaceable function numFlux = ATHOS.Components.Numerics.Euler3Eqs.HLLC_Flux
          constrainedby ATHOS.Components.Numerics.Euler3Eqs.PartialNumFlux
          "Numerical flux for the 1D vapor equations (default HLLC, the flux used by Sockeye; LLF_Flux is more dissipative)"
          annotation (choicesAllMatching=true, Dialog(tab="Discretization", group="Vapour scheme"));

        // --- Startup (see Parts.VaporCore3Eqs; used only with startup = true) ---
        parameter SI.Length sigma_coll(min=0) = 3.567e-10
          "Collision diameter of the working-fluid molecule (default: sodium, [Sv]; set it for another fluid)"
          annotation (Dialog(tab="Startup", enable=startup));
        parameter Real Kn_coeff = 1.051 "lambda = Kn_coeff*k_B*T/(sqrt(2)*pi*sigma^2*p) ([CF])"
          annotation (Dialog(tab="Startup", enable=startup));
        parameter Real Kn_th = 1 "Continuum threshold: wall wherever Kn >= Kn_th. Default 1: upper bound of the vapour transport (transition band treated as continuum); Kn_th = 0.01 (conventional continuum limit, [H], [F]) is the lower bound"
          annotation (Dialog(tab="Startup", enable=startup));
        parameter Real r_Kn(min=1.0001) = 1.5 "Transition band: fully continuum for Kn <= Kn_th/r_Kn"
          annotation (Dialog(tab="Startup", enable=startup));
        parameter ATHOS.Components.Types.WallSwitching wallSwitching=ATHOS.Components.Types.WallSwitching.Hysteresis
          "Hysteresis (DEFAULT, binary wall as [H], one event per switch) or Smooth (C1 ramp; very slow face openings)"
          annotation (Evaluate=true, Dialog(tab="Startup", enable=startup));
        parameter SI.Temperature T_floor(displayUnit="K") = 450 "Lowest vapour temperature of non-continuum cells (> 400 K)"
          annotation (Dialog(tab="Startup", enable=startup));

        ATHOS.Components.Parts.VaporCore3Eqs vapour(
          redeclare final package Medium = Medium,
          redeclare final function numFlux = numFlux,
          final Dwick_i=Dwick_i,
          final Dwick_o=Dwick_o,
          final Dclad_i=Dclad_i,
          final Dclad_o=Dclad_o,
          final Dwick_i_x=Dwick_i_x,
          final Dwick_o_x=Dwick_o_x,
          final Dclad_i_x=Dclad_i_x,
          final Dclad_o_x=Dclad_o_x,
          final faceAreaMean=faceAreaMean,
          final Lev=Lev,
          final Lad=Lad,
          final Lcon=Lcon,
          final n_ev=n_ev,
          final n_ad=n_ad,
          final n_con=n_con,
          final Top=Top,
          final g_x=g_x,
          final wick=wick,
          final startup=startup,
          final frictionOn=frictionOn,
          final secondOrder=secondOrder,
          final u_nom=u_nom,
          final SteadyState_init=steadyState_init,
          final T_start=T_start,
          final sigma_coll=sigma_coll,
          final Kn_coeff=Kn_coeff,
          final Kn_th=Kn_th,
          final r_Kn=r_Kn,
          final wallSwitching=wallSwitching,
          final T_floor=T_floor,
          f_dry=f_dry,
          L_inactive=L_inactive)
          "Compressible vapour core (startup logic with startup = true)"
          annotation (Placement(transformation(extent={{-60,30},{60,80}})));

        // --- Aliases of the vapour core ---
        Real rhou[n](each unit="kg/(m2.s)") = vapour.rhou "Vapor momentum density rho*u";
        Real rhoE[n](each unit="J/m3") = vapour.rhoE "Vapor total energy density rho*E";
        SI.SpecificEnthalpy h[n] = vapour.h "Vapor specific enthalpy";
        SI.Temperature T_int[n] = vapour.T_int "Interfacial temperature T_sat(p)";
        Real q_int[n](each unit="W/m2") = vapour.q_int "Heat flux from interface to vapor";
        Real q_int_l[n](each unit="W/m2") = vapour.q_int_l "Heat flux from interface to liquid";
        Real q_prime_adv[n](each unit="W/m") = vapour.q_prime_adv "Advective power per unit length";
        // --- Startup diagnostics (trivial without startup: w = 1, phi = 1 inside, regime = 2 above Tm) ---
        Real Kn[n] = vapour.Kn "Knudsen number";
        Real w[n] = vapour.w "Continuum activity (1 = continuum)";
        Real w_ex[n] = vapour.w_ex "Wick-exchange activity (0 = wick below T_floor)";
        Real phi[n + 1] = vapour.phi "Face opening (0 = wall)";
        Real regime[n] = vapour.regime "0 = wick frozen, 1 = rarefied/transition, 2 = continuum";
        Real continuumFraction = vapour.L_continuum/Lhp "Fraction of the length in the continuum regime";
        Real f_pool[n] = vapour.f_pool "Inactive (pool) fraction of each cell";

      equation
        connect(vapour.InterfacePort, wall.InterfacePort) annotation (Line(points={{0,30},{0,-30}}, color={191,0,0}));
        connect(vapour.q_prime_adv, wall.q_prime_adv) annotation (Line(points={{36,27.5},
                {36,-25}},                                                                          color={0,0,127}));
        T = vapour.T;
        rho = vapour.rho;
        u = vapour.u;
        p = vapour.p;
        Gamma_int = vapour.Gamma_int;
        L_open = vapour.L_open "Lhp without startup";
        assert(startup or (not poolModel and L_ncg <= 0),
          "HeatPipe3Eqs: the inactive length (poolModel, L_ncg) needs the moving-wall core: set startup = true (it also runs from a hot state)");

        annotation (Documentation(info="<html>
<p>
      This model implements the <b>Liquid-Conduction, Vapor-Flow (LCVF)</b> framework developed for the Sockeye
      application. The framework couples a one-dimensional compressible vapor flow model (mass, momentum,
      energy) with a two-dimensional axisymmetric heat conduction analysis for the wick, liquid annulus,
      and cladding regions, joined by kinetic-theory interfacial heat and mass transfer closures.
    </p>
    <h4>Structure</h4>
    <p>Assembled from <code>Parts.WickConduction2D</code> (<code>wall</code>, the SAME conduction part
    as HeatPipe2Eqs) and <code>Parts.VaporCore3Eqs</code> (<code>vapour</code>) on
    <code>BaseClasses.PartialHeatPipe</code> (geometry, wick record, thermal ports at the outer surface, capillary
    limit and dry-out, diagnostic by default with <code>capillaryFeedback = false</code>). The Medium must provide
    <code>VaporEnthalpyDensity_block</code> and <code>SaturationTemperature_fun</code> (Media.Sodium and
    Media.Potassium do). Default <code>eps_Edot = 1e-9</code> W (regularization of the advection normalization;
    1e-3 W with startup).</p>
    <h4>Startup (<code>startup = true</code>)</h4>
    <p>The same component runs the frozen startup ([H] Sec. 2.2): Knudsen-driven moving wall, local
    saturation equilibrium of the cells whose wick is below T_floor, Riemann end walls, inactive length (parameters in the
    Startup tab, see <code>Parts.VaporCore3Eqs</code>). The flag also changes the defaults
    <code>steadyState_init = false</code>, <code>eps_Edot = 1e-3 W</code> and the nominal of the conservative states
    (<code>rho_nominal</code>). The initial temperature is the user parameter <code>T_start</code> (default
    <code>Top</code>; e.g. 300 K for a frozen start); the vapour starts at
    <code>max(T_start, T_floor)</code>. Startup stages (diagnostic <code>regime</code>):</p>
    <ul>
      <li>0, frozen: wick surface below Tm; the vapour cell is closed by walls and exchanges nothing; the pipe
      heats up by conduction only;</li>
      <li>1, rarefied/transition: Kn &gt; Kn_th; still closed by walls, but in local saturation equilibrium with
      its wick once l_T &gt; T_floor + dT_exchange;</li>
      <li>2, continuum: Kn &le; Kn_th; the cell joins the compressible flow domain, and the wall moves on.</li>
    </ul>
    <p>The wick conduction uses the liquid properties below the melting point (clamped at Tm) and neglects the latent
    heat of fusion, as in [H].</p>
    <h4>Numerics</h4>
    <p>
      Cell-centered finite volumes; replaceable numerical flux (default <code>HLLC_Flux</code>, the
      flux used in Sockeye; <code>LLF_Flux</code> available). Optional 2nd-order MUSCL reconstruction
      of the primitive variables (parameter <code>secondOrder</code>) with an event-free, differentiable van Albada limiter
      formulated for the non-uniform axial mesh. Wall boundary conditions are imposed directly on the
      fluxes. The 2D conduction uses a zoned radial mesh aligned with the material interfaces and series
      face conductivities in the radial direction. Per-cell diameters (quasi-1D core) are accepted. Sources of
      the vapour numerics (section, page, equation): <a href=\"modelica://ATHOS.Components.Numerics\">Numerics</a>.
    </p>
    <h4>Main Assumptions</h4>
    <ul>
      <li>Single-phase compressible flow for the vapor core.</li>
      <li>Liquid phase modeled via conduction with an advection source term correction.</li>
      <li>Negligible interface recession (constant vapor cross-sectional area A_v).</li>
      <li>Thermal resistance between the cladding and working fluid is neglected.</li>
    </ul>

<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
<tr><td valign=\"top\">[CF]</td>
    <td valign=\"top\">Y. Cao, A. Faghri, <em>A numerical analysis of high-temperature heat pipe startup from the frozen state</em>, Journal of Heat Transfer 115(1) (1993) 247-254. <a href=\"https://doi.org/10.1115/1.2910657\">doi:10.1115/1.2910657</a></td></tr>
<tr><td valign=\"top\">[F]</td>
    <td valign=\"top\">A. Faghri, <em>Heat Pipe Science and Technology</em>, 2nd ed., Global Digital Press, 2016.</td></tr>
<tr><td valign=\"top\">[Sv]</td>
    <td valign=\"top\">R.A. Svehla, <em>Estimated Viscosities and Thermal Conductivities of Gases at High Temperatures</em>, NASA TR R-132, 1962.</td></tr>
</table>
</html>"));
      end HeatPipe3Eqs;
      annotation (Documentation(info="<html>
<p><a href=\"modelica://ATHOS.Components.HighFidelity3Eqs.HeatPipe3Eqs\">HeatPipe3Eqs</a>: liquid-conduction,
vapour-flow heat pipe of Sockeye [H] with a compressible vapour core (mass, momentum, energy).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
</table>
</html>"));
    end HighFidelity3Eqs;
    annotation (Documentation(info="<html>
<p>Heat-pipe components of the library. All of them share the geometry and the axial mesh
(<a href=\"modelica://ATHOS.Components.BaseClasses.PartialGeometry\">BaseClasses.PartialGeometry</a>), the wick record
(<a href=\"modelica://ATHOS.Wicks.WickGeometry\">Wicks.WickGeometry</a>), the solid-material options and the distributed
thermal ports on the outer surface of the pipe, so that a test bench changes the fidelity by redeclaring the heat pipe
only.</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Component</th><th>Physics</th><th>Typical use</th><th>Frozen startup</th></tr>
<tr><td><a href=\"modelica://ATHOS.Components.ResistanceNetwork.HeatPipeResistanceNetwork\">ResistanceNetwork.HeatPipeResistanceNetwork</a></td>
    <td>steady radial resistances, one isothermal vapour node</td><td>system level, sizing</td><td>no</td></tr>
<tr><td><a href=\"modelica://ATHOS.Components.Conduction.HeatPipeConduction2D\">Conduction.HeatPipeConduction2D</a></td>
    <td>2D conduction with melting, vapour as an effective conductor capped by the sonic limit [Y22], [Y25]</td>
    <td>frozen startup at low cost</td><td>yes</td></tr>
<tr><td><a href=\"modelica://ATHOS.Components.VaporSaturated2Eqs.HeatPipe2Eqs\">VaporSaturated2Eqs.HeatPipe2Eqs</a></td>
    <td>LCVF: 2D wall conduction + saturated 1D vapour (mass, momentum)</td><td>long transients, capillary limit</td>
    <td>yes, <code>startup = true</code></td></tr>
<tr><td><a href=\"modelica://ATHOS.Components.HighFidelity3Eqs.HeatPipe3Eqs\">HighFidelity3Eqs.HeatPipe3Eqs</a></td>
    <td>LCVF: 2D wall conduction + compressible 1D vapour (mass, momentum, energy) [H]</td>
    <td>reference solution, sonic and compressible effects</td><td>yes, <code>startup = true</code></td></tr>
</table>
<h4>Structure</h4>
<ul>
<li><a href=\"modelica://ATHOS.Components.BaseClasses\">BaseClasses</a>: geometry and axial mesh; common part of the
liquid-conduction, vapour-flow (LCVF) heat pipes (wick record, ports, conduction part, capillary limit, inactive length,
limit monitor);</li>
<li><a href=\"modelica://ATHOS.Components.Parts\">Parts</a>: the wall conduction and the two vapour cores, coupled
cell by cell;</li>
<li><a href=\"modelica://ATHOS.Components.Numerics\">Numerics</a>: slope limiter, numerical fluxes, wall pressure and
the functions of the capillary limit;</li>
<li><a href=\"modelica://ATHOS.Components.Types\">Types</a>: enumerations of the components.</li>
</ul>
<p>HeatPipe2Eqs and HeatPipe3Eqs extend BaseClasses.PartialHeatPipe and differ only in the vapour core they plug in.
With <code>startup = true</code> both switch on the Knudsen-driven moving wall of [H] Sec. 2.2 for the frozen
startup.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
<tr><td valign=\"top\">[Y22]</td>
    <td valign=\"top\">J. Yoo, M. Song, S. Qin, P. Sabharwall, <em>A conduction-based heat-pipe model for analyzing the entire process of liquid-metal heat-pipe startup</em>, NURETH-19, 2022, INL/CON-21-63594.</td></tr>
<tr><td valign=\"top\">[Y25]</td>
    <td valign=\"top\">J. Yoo, M. Song, S. Qin, <em>Development of a conduction-based model for analyzing frozen startup of alkali-metal heat pipes</em>, Applied Thermal Engineering 278 (2025) 127475. <a href=\"https://doi.org/10.1016/j.applthermaleng.2025.127475\">doi:10.1016/j.applthermaleng.2025.127475</a></td></tr>
</table>
</html>"));
  end Components;

  // --- Auxiliary components ---
  package Auxiliary "Auxiliary thermal components for the test benches"
    extends Modelica.Icons.Package;

  partial model HollowCylinderBase
    "Hollow cylinder, 2D axisymmetric conduction (finite volumes)"

    import SI = Modelica.Units.SI;

    constant Real pi = Modelica.Constants.pi;

    // --- Bulk properties ---
    parameter Boolean useMaterial = false
      "true: k(T), cp(T) and rho of Material at the local temperature (rho at T_start); false: constants rho_nom, c_nom, k_nom"
      annotation (Evaluate=true, Dialog(group="Material"));
    replaceable package Material = ATHOS.Media.Solids.TZM constrainedby
        ATHOS.Media.Solids.PartialSolidMaterial                           "Solid material (used if useMaterial)"
      annotation (choicesAllMatching=true, Dialog(group="Material", enable=useMaterial));
    parameter SI.Density rho_nom = 3697 "Density (used if not useMaterial)"
      annotation (Dialog(group="Material", enable=not useMaterial));
    parameter SI.SpecificHeatCapacity c_nom = 641 "Specific heat capacity (used if not useMaterial)"
      annotation (Dialog(group="Material", enable=not useMaterial));
    parameter SI.ThermalConductivity k_nom = 77 "Thermal conductivity (used if not useMaterial)"
      annotation (Dialog(group="Material", enable=not useMaterial));

    // --- Geometry and initial condition ---
    parameter SI.Temperature T_start(min=0) = 300 "Initial temperature (initial guess if SteadyState_init)";
    parameter SI.Length L_tot(min=Modelica.Constants.small) = 1.0 "Total axial length";
    parameter SI.Radius R_in(min=Modelica.Constants.small) = 1e-2 "Inner radius of the hollow cylinder (must be > 0)";
    parameter SI.Radius R_ext(min=Modelica.Constants.small) = 2e-2 "Outer radius of the hollow cylinder";
    parameter Boolean SteadyState_init = false "true: der(T) = 0 at t = 0; false: uniform T = T_start";

    // --- Spatial discretisation ---
    parameter Integer nZ(min=1) = 30 "Number of axial control volumes";
    parameter Integer nR(min=2) = 10 "Number of radial control volumes";
    parameter Real radialStretch(min=0) = 0 "Symmetric radial mesh stretching; 0 gives a uniform mesh";

    // --- Equivalent wall (default: the real wall, all factors 1) ---
    parameter Real kFactor[nZ](each min=Modelica.Constants.small) = fill(1, nZ)
      "Multiplier of the RADIAL conductivity of each axial segment (1 = bulk material). A value > 1 gives the equivalent
     conductivity of a wall whose inner radius is larger than R_in (same radial resistance)"
      annotation (Dialog(group="Equivalent wall"));
    parameter Real metalFraction[nZ](each min=Modelica.Constants.small, each max=1) = fill(1, nZ)
      "Fraction of the modelled cross-section that really exists in each axial segment (1 = all of it). It multiplies the
     cell masses and the AXIAL conductivity, so that heat capacity and axial conduction are those of the real wall"
      annotation (Dialog(group="Equivalent wall"));

    final parameter SI.Length dz = L_tot/nZ;
    final parameter SI.Length z_interface[nZ + 1] = linspace(0, L_tot, nZ + 1);
    final parameter SI.Length z[nZ] = {0.5*(z_interface[j] + z_interface[j + 1]) for j in 1:nZ};

    final parameter Real xiR[nR + 1] = {(i - 1)/nR for i in 1:(nR + 1)};
    final parameter Real xiR_mapped[nR + 1] =
      if radialStretch > 1e-6 then
        {0.5*(1 + Modelica.Math.tanh(radialStretch*(2*xiR[i] - 1))/Modelica.Math.tanh(radialStretch)) for i in 1:(nR + 1)}
      else xiR;
    final parameter SI.Radius r_interface[nR + 1] = {R_in + (R_ext - R_in)*xiR_mapped[i] for i in 1:(nR + 1)};
    final parameter SI.Radius r[nR] = {0.5*(r_interface[i] + r_interface[i + 1]) for i in 1:nR};
    final parameter SI.Length drCell[nR] = {r_interface[i + 1] - r_interface[i] for i in 1:nR};

    // --- Control-volume geometry ---
    final parameter SI.Area A_ring[nR] = {pi*(r_interface[i + 1]^2 - r_interface[i]^2) for i in 1:nR};
    final parameter SI.Area A_tot = pi*(R_ext^2 - R_in^2);
    final parameter SI.Volume V2D[nR, nZ] = {{A_ring[i]*dz for j in 1:nZ} for i in 1:nR};
    final parameter SI.Volume V_tot = A_tot*L_tot;
    final parameter SI.Density rho_ref = if useMaterial then Material.density(T_start) else rho_nom
      "Density of the (fixed) cell masses";
    final parameter SI.Mass m_cell[nR, nZ] = {{metalFraction[j]*rho_ref*V2D[i, j] for j in 1:nZ} for i in 1:nR}
      "Cell mass";

    SI.Temperature T[nR, nZ](each start=T_start) "Cell-average temperature";
    SI.ThermalConductivity k[nR, nZ] "Thermal conductivity of the material";
    SI.SpecificHeatCapacity c[nR, nZ] "Specific heat capacity";
    SI.HeatCapacity C_cell[nR, nZ] "Cell heat capacity";
    SI.HeatFlowRate Q_gen[nR, nZ] "Heat generated in each cell (defined by the extending model)";

    // Conductances: exact cylindrical resistance radially (with the half-cell resistances towards the surfaces),
    // series (harmonic) averaging axially
    SI.ThermalConductance G_r_interface[nR - 1, nZ];
    SI.ThermalConductance G_z_interface[nR, nZ - 1];
    SI.ThermalConductance G_r_inner[nZ];
    SI.ThermalConductance G_r_outer[nZ];
    SI.ThermalConductance G_z_lower[nR];
    SI.ThermalConductance G_z_upper[nR];

    // Heat flow rates leaving a cell through each face (negative = heat input to the cell)
    SI.HeatFlowRate phi_r_in[nR, nZ];
    SI.HeatFlowRate phi_r_out[nR, nZ];
    SI.HeatFlowRate phi_z_in[nR, nZ];
    SI.HeatFlowRate phi_z_out[nR, nZ];

    // Diagnostics
    SI.Temperature T_avg "Volume-weighted average temperature";
    SI.Energy E_stored(start=0, fixed=true) "Sensible energy accumulated from the initial state";
    SI.Power P_accumulated "Rate of change of sensible energy";
    SI.Power P_ports "Net heat flow entering through all ports";
    SI.Power P_gen "Total generated power";
    SI.Power energyResidual "P_ports + P_gen - P_accumulated; should remain near zero";
    SI.HeatFlowRate Q_flow_in "Total heat entering from the inner surface";
    SI.HeatFlowRate Q_flow_out "Total heat leaving from the outer surface";

    Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_a portInner[nZ] "Inner cylindrical surface"
      annotation (Placement(transformation(extent={{-110,-10},{-90,10}})));
    Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_b portOuter[nZ] "Outer cylindrical surface"
      annotation (Placement(transformation(extent={{90,-10},{110,10}})));
    Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_a portLower[nR] "Lower axial face; unconnected means adiabatic"
      annotation (Placement(transformation(extent={{-10,-110},{10,-90}})));
    Modelica.Thermal.HeatTransfer.Interfaces.HeatPort_b portUpper[nR] "Upper axial face; unconnected means adiabatic"
      annotation (Placement(transformation(extent={{-10,90},{10,110}})));

  initial equation
    if SteadyState_init then
      for j in 1:nZ loop
        for i in 1:nR loop
          der(T[i, j]) = 0;
        end for;
      end for;
    else
      for j in 1:nZ loop
        for i in 1:nR loop
          T[i, j] = T_start;
        end for;
      end for;
    end if;

  equation
    assert(R_ext > R_in, "R_ext must be larger than R_in");

    // --- Properties ---
    for j in 1:nZ loop
      for i in 1:nR loop
        k[i, j] = if useMaterial then Material.thermalConductivity(T[i, j]) else k_nom;
        c[i, j] = if useMaterial then Material.specificHeatCapacity(T[i, j]) else c_nom;
        C_cell[i, j] = m_cell[i, j]*c[i, j];
      end for;
    end for;

    // --- Radial conductances (kFactor) ---
    for j in 1:nZ loop
      G_r_inner[j] = 2*pi*dz*kFactor[j]*k[1, j]/Modelica.Math.log(r[1]/R_in);
      G_r_outer[j] = 2*pi*dz*kFactor[j]*k[nR, j]/Modelica.Math.log(R_ext/r[nR]);
      for i in 1:(nR - 1) loop
        G_r_interface[i, j] = 2*pi*dz*kFactor[j]/(Modelica.Math.log(r_interface[i + 1]/r[i])/k[i, j]
          + Modelica.Math.log(r[i + 1]/r_interface[i + 1])/k[i + 1, j]);
      end for;
    end for;

    // --- Axial conductances (metalFraction) ---
    for j in 1:(nZ - 1) loop
      for i in 1:nR loop
        G_z_interface[i, j] = A_ring[i]/(0.5*dz/(metalFraction[j]*k[i, j]) + 0.5*dz/(metalFraction[j + 1]*k[i, j + 1]));
      end for;
    end for;
    for i in 1:nR loop
      G_z_lower[i] = 2*A_ring[i]*metalFraction[1]*k[i, 1]/dz;
      G_z_upper[i] = 2*A_ring[i]*metalFraction[nZ]*k[i, nZ]/dz;
    end for;

    // --- Boundary heat flows ---
    for j in 1:nZ loop
      portInner[j].Q_flow = G_r_inner[j]*(portInner[j].T - T[1, j]);
      portOuter[j].Q_flow = G_r_outer[j]*(portOuter[j].T - T[nR, j]);
    end for;
    for i in 1:nR loop
      portLower[i].Q_flow = G_z_lower[i]*(portLower[i].T - T[i, 1]);
      portUpper[i].Q_flow = G_z_upper[i]*(portUpper[i].T - T[i, nZ]);
    end for;

    // --- Face heat flows and cell energy balances ---
    for j in 1:nZ loop
      for i in 1:nR loop
        if i == 1 then
          phi_r_in[i, j] = -portInner[j].Q_flow;
        else
          phi_r_in[i, j] = G_r_interface[i - 1, j]*(T[i, j] - T[i - 1, j]);
        end if;
        if i == nR then
          phi_r_out[i, j] = -portOuter[j].Q_flow;
        else
          phi_r_out[i, j] = G_r_interface[i, j]*(T[i, j] - T[i + 1, j]);
        end if;
        if j == 1 then
          phi_z_in[i, j] = -portLower[i].Q_flow;
        else
          phi_z_in[i, j] = G_z_interface[i, j - 1]*(T[i, j] - T[i, j - 1]);
        end if;
        if j == nZ then
          phi_z_out[i, j] = -portUpper[i].Q_flow;
        else
          phi_z_out[i, j] = G_z_interface[i, j]*(T[i, j] - T[i, j + 1]);
        end if;

        C_cell[i, j]*der(T[i, j]) = Q_gen[i, j] - (phi_r_in[i, j] + phi_r_out[i, j] + phi_z_in[i, j] + phi_z_out[i, j]);
      end for;
    end for;

    T_avg = sum(sum(T[i, j]*V2D[i, j] for j in 1:nZ) for i in 1:nR)/V_tot;
    P_accumulated = sum(sum(C_cell[i, j]*der(T[i, j]) for j in 1:nZ) for i in 1:nR);
    der(E_stored) = P_accumulated;
    P_gen = sum(sum(Q_gen[i, j] for j in 1:nZ) for i in 1:nR);
    P_ports = sum(portInner[j].Q_flow + portOuter[j].Q_flow for j in 1:nZ) + sum(portLower[i].Q_flow + portUpper[i].Q_flow for i in 1:nR);
    energyResidual = P_ports + P_gen - P_accumulated;
    Q_flow_in = sum(portInner[j].Q_flow for j in 1:nZ);
    Q_flow_out = -sum(portOuter[j].Q_flow for j in 1:nZ);

    annotation (Documentation(info="<html>
<p>Axisymmetric hollow cylinder, cell-centred finite volumes (scheme of L. Tutolo's HollowCylinderBase): exact
  cylindrical radial resistances with half-cell resistances towards both surfaces, harmonic axial averaging,
  optional tanh radial stretching. Ports: inner and outer surfaces (one per axial segment) and the two end faces
  (unconnected = adiabatic). The extending model defines the cell source <code>Q_gen</code>.</p>
  <p>Properties: constants <code>rho_nom, c_nom, k_nom</code> (default) or, with <code>useMaterial = true</code>,
  k(T) and cp(T) of <code>Material</code> (a package of Media.Solids) at the cell temperature; the cell masses use the
  density at T_start. Equivalent wall: <code>kFactor</code> multiplies the radial
  conductivity, <code>metalFraction</code> the cell masses and the axial conductivity; both 1 by default.</p>
</html>"),
    Icon(graphics={
          Text(
            extent={{-136,148},{136,114}},
            textString="%name",
            textColor={0,0,255}),
          Ellipse(
            extent={{-100,100},{100,-100}},
            lineColor={28,108,200},
            fillColor={170,170,170},
            fillPattern=FillPattern.CrossDiag),
          Ellipse(
            extent={{-60,60},{60,-60}},
            lineColor={28,108,200},
            fillColor={255,255,255},
            fillPattern=FillPattern.Solid)}));
  end HollowCylinderBase;

  model HollowCylinderHeater
    "Hollow cylinder with uniform volumetric heat generation"
    extends HollowCylinderBase;
    Modelica.Blocks.Interfaces.RealInput Q_in(unit="W") "Total generated power"
      annotation (Placement(transformation(extent={{-140,40},{-100,80}})));
  equation
    for j in 1:nZ loop
      for i in 1:nR loop
        Q_gen[i, j] = Q_in*V2D[i, j]/V_tot;
      end for;
    end for;
    annotation (Documentation(info="<html>
<p>HollowCylinderBase with the power <code>Q_in</code> generated uniformly in the volume.
  With the four SAFE-30 cartridge heaters homogenised into one annulus that preserves their total heat capacity this
  is the 2D-axisymmetric heater of [H] Fig. 10b.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
</table>
</html>"));
  end HollowCylinderHeater;

  model HollowCylinder "Hollow cylinder without heat generation"
    extends HollowCylinderBase;
  equation
    Q_gen = zeros(nR, nZ);
    annotation (Documentation(info="<html>
<p>HollowCylinderBase with no internal source: constant properties rho_nom, c_nom, k_nom, or a material of
  Media.Solids with useMaterial = true. Used for the radiation shields of the Jang bench.</p>
</html>"));
  end HollowCylinder;


    model GreyRadiation
      "Grey-body radiation with temperature-dependent emissivity"
      extends Modelica.Thermal.HeatTransfer.Interfaces.Element1D;
      parameter Modelica.Units.SI.Area Gr_ref "Net radiation conductance at T_ref (emissivity*view factor*area)";
      parameter Real n_eps = 0 "Temperature exponent of the emissivity, evaluated at the surface temperature port_a.T";
      parameter Modelica.Units.SI.Temperature T_ref(displayUnit="K") = 900 "Reference temperature (eps = eps_ref)";
    equation
      Q_flow = Gr_ref*(noEvent(max(port_a.T, 1))/T_ref)^n_eps*Modelica.Constants.sigma*(port_a.T^4 - port_b.T^4);
      annotation (
        Icon(graphics={
            Rectangle(extent={{-50,80},{50,-80}}, lineColor={0,0,0}, fillColor={192,192,192}, fillPattern=FillPattern.Backward),
            Line(points={{-90,0},{-50,0}}, color={191,0,0}),
            Line(points={{50,0},{90,0}}, color={191,0,0}),
            Line(points={{-30,40},{30,40}}, color={191,0,0}, arrow={Arrow.None,Arrow.Filled}),
            Line(points={{-30,-40},{30,-40}}, color={191,0,0}, arrow={Arrow.None,Arrow.Filled}),
            Text(extent={{-150,125},{150,85}}, textString="%name", textColor={0,0,255})}),
        Documentation(info="<html>
<p>Radiative exchange between two surfaces with</p>
<blockquote><pre>
Q_flow = Gr_ref (T_a/T_ref)^n_eps sigma (T_a^4 - T_b^4)
</pre></blockquote>
<p>where Gr<sub>ref</sub> is the net radiation conductance (emissivity times view factor times area) at T<sub>ref</sub>.
With <code>n_eps</code> = 0 it is identical to Modelica.Thermal.HeatTransfer.Components.BodyRadiation.</p>
<p>Same sign convention as <code>Modelica.Thermal.HeatTransfer.Components.BodyRadiation</code> (Q_flow &gt; 0 from
port_a to port_b). The emissivity scales with (T/T_ref)^n_eps at the surface temperature port_a.T. Used by the SAFE-30
startup benches: the late shutdown of [VD] Fig. 15 (condenser end cooled only by radiation) implies an
effective emissivity of ~0.19 at ~450 K, while the full-power balance implies ~0.4 at ~900 K; n_eps = 1 reproduces both
(an indicative trend, consistent with Hagen-Rubens for a resistivity proportional to T).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[VD]</td>
    <td valign=\"top\">M.K. Van Dyke, J.J. Martin, M.G. Houts, <em>Overview of Non-nuclear Testing of the Safe, Affordable 30-kW Fission Engine, Including End-to-End Demonstrator Testing</em>, NASA/TM-2003-212930, 2003.</td></tr>
</table>
</html>"));
    end GreyRadiation;
    annotation (Documentation(info="<html>
<p>Thermal components used by the test benches around the heat pipes:</p>
<ul>
<li><a href=\"modelica://ATHOS.Auxiliary.HollowCylinderBase\">HollowCylinderBase</a>: 2D axisymmetric finite-volume
hollow cylinder (conduction only), with constant properties or the k(T), c<sub>p</sub>(T) of a solid of Media.Solids;</li>
<li><a href=\"modelica://ATHOS.Auxiliary.HollowCylinderHeater\">HollowCylinderHeater</a>: the same with uniform volumetric
heat generation (electric heaters);</li>
<li><a href=\"modelica://ATHOS.Auxiliary.HollowCylinder\">HollowCylinder</a>: the same without heat generation (radiation
shields, passive walls);</li>
<li><a href=\"modelica://ATHOS.Auxiliary.GreyRadiation\">GreyRadiation</a>: grey-body radiation with an emissivity that
depends on temperature.</li>
</ul>
<p>The surface ports of the hollow cylinders use the same convention as the ports of the heat pipes (one per axial
segment, at the surface temperature), so the two can be connected directly.</p>
</html>"));
  end Auxiliary;

  // --- Validation Tests ---
  package ValidationTests
    "Validation and verification benches of the heat-pipe components"

    extends Modelica.Icons.ExamplesPackage;

    package BaseClasses
      "Common benches of the validation tests (replaceable heat pipe)"
      extends Modelica.Icons.BasesPackage;

      partial model PartialIvanovskii
        "Ivanovskii sodium heat pipe, 615 W, steady state (replaceable heat pipe)"

        // --- Import libraries ---
        import SI = Modelica.Units.SI;

        // --- Case data ([H] Sec. 3.3) ---
        parameter SI.Power Q = 615 "Power, applied uniformly on the outer surface of the liquid layer in the evaporator";
        parameter SI.CoefficientOfHeatTransfer h_conv = 95.4
          "Condenser convection coefficient ([H]: 95.4 W/(m2 K), by trial and error to match the operating temperature)";
        parameter SI.Temperature T_inf(displayUnit="K") = 300 "External temperature of the convection";

        // --- Heat pipe ([H] Table 3; cladding neglected as in [H]) ---
        replaceable ATHOS.Components.BaseClasses.PartialHeatPipe HP(
          redeclare package Medium = ATHOS.Media.Sodium,
          Dwick_i=0.014,
          Dwick_o=0.014 + 2*0.4e-3,
          Dclad_i=0.014 + 2*0.4e-3 + 2*0.5e-3,
          Dclad_o=0.014 + 2*0.4e-3 + 2*0.5e-3,
          Lev=0.10,
          Lad=0.05,
          Lcon=0.25,
          n_ev=20,
          n_ad=10,
          n_con=50,
          nR_wick=2,
          nR_gap=2,
          nR_clad=0,
          n_HP=1,
          Top=823,
          T_start=823,
          steadyState_init=true,
          g_x=0,
          wick(
            wickType=ATHOS.Wicks.WickType.Annular,
            porosity_screen=0.33,
            poreRadiusDefinition=ATHOS.Wicks.PoreRadiusDefinition.UserDefined,
            r_eff_user=0.45e-3,
            K_screen=1e-9)) "Heat pipe (redeclared by the concrete tests)"
          annotation (Placement(transformation(extent={{-32,-30},{32,10}})));

        // --- Source and sink ---
        Modelica.Thermal.HeatTransfer.Sources.FixedHeatFlow fixedHeatFlow[HP.n_ev](
          each Q_flow=Q/HP.n_ev) "Uniform heat input on the evaporator"
          annotation (Placement(transformation(extent={{-100,-2},{-80,18}})));
        Modelica.Thermal.HeatTransfer.Components.Convection convection[HP.n_con]
          "Condenser convection, one element per condenser cell"
          annotation (Placement(transformation(extent={{50,-38},{70,-18}})));
        Modelica.Blocks.Sources.Constant const[HP.n_con](
          each k=h_conv*Modelica.Constants.pi*HP.Dclad_o*HP.dx_con)
          "Thermal conductance h*pi*D_o*dx of each condenser cell"
          annotation (Placement(transformation(extent={{22,24},{42,44}})));
        Modelica.Thermal.HeatTransfer.Sources.FixedTemperature fixedTemperature[HP.n_con](
          each T(displayUnit="K") = T_inf) "Ambient of the convection"
          annotation (Placement(transformation(
              extent={{-10,-10},{10,10}},
              rotation=180,
              origin={100,-28})));

        // --- Experimental data, [H] Fig. 8 (digitized from [Iv]) ---
        parameter SI.Length x_exp[11] = {0.0033846, 0.0232308, 0.0421538, 0.0624615, 0.0832308, 0.1026154,
          0.1552308, 0.2041538, 0.2530769, 0.3010769, 0.3527693} "Axial position of the measurements";
        parameter SI.Temperature T_exp[11](each displayUnit="K") = {827.0531, 826.9342, 825.5414, 823.7410, 821.5329,
          817.9490, 817.1507, 819.5456, 820.9554, 822.1444, 823.1635} "Measured vapour temperature";

        // --- Post-processing ---
        SI.Length x[HP.n] = HP.x "Cell centres";
        SI.Temperature T_vap[HP.n] = HP.T "Vapour temperature";
        SI.Temperature T_mod_at_exp[11] = {Modelica.Math.Vectors.interpolate(HP.x, T_vap, x_exp[i]) for i in 1:11}
          "Model vapour temperature interpolated at the measurement positions";
        SI.TemperatureDifference dT_err[11] = T_mod_at_exp - T_exp "Model - experiment";
        SI.HeatFlowRate Q_out = sum(convection.solid.Q_flow) "Heat removed by the condenser";
        SI.Temperature T_vapor_avg = sum(HP.T)/HP.n "Vapour temperature averaged over the whole length ([ATHOS] Table)";
        SI.Temperature T_surf_ev_avg = sum(HP.T_o[1:HP.n_ev])/HP.n_ev "Outer surface temperature averaged over the evaporator";
        SI.Temperature T_surf_con_avg = sum(HP.T_o[HP.n_ev + HP.n_ad + 1:HP.n])/HP.n_con
          "Outer surface temperature averaged over the condenser";

      equation
        connect(fixedHeatFlow.port, HP.EvaporatorPort)
          annotation (Line(points={{-80,8},{-34.8,8},{-34.8,8.4}},    color={191,0,0}));
        connect(HP.CondenserPort, convection.solid)
          annotation (Line(points={{34.8,-28},{50,-28}}, color={191,0,0}));
        connect(const.y, convection.Gc)
          annotation (Line(points={{43,34},{60,34},{60,-18}},color={0,0,127}));
        connect(convection.fluid, fixedTemperature.port)
          annotation (Line(points={{70,-28},{90,-28}}, color={191,0,0}));

        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-120,-60},{120,60}})),
          Documentation(info="<html>
<p><b>Reference:</b> [Iv], experiment as modelled by [H] Sec. 3.3.</p>
<p><b>Setup:</b> sodium heat pipe with screen wick and liquid annulus, evaporator 10 cm, adiabatic 5 cm, condenser 25 cm (active length); 615 W uniform on the evaporator, convection to 300 K on the condenser. Steady state.</p>
<p><b>Objective:</b> axial vapour temperature against the measurements (<code>T_vap</code>, <code>T_exp</code>, <code>dT_err</code>), with the heat balance <code>Q_out</code> = <code>Q</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[Iv]</td>
    <td valign=\"top\">M.N. Ivanovskii, V.P. Sorokin, I.V. Yagodkin, <em>The Physical Principles of Heat Pipes</em>, Clarendon Press, Oxford, 1982.</td></tr>
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
<tr><td valign=\"top\">[ATHOS]</td>
    <td valign=\"top\">L. Tutolo, R. Boccelli, S. Lorenzi, <em>A Multi-Fidelity Object-Oriented Modelica Library for Liquid-Metal Heat Pipes in Space Nuclear Systems</em>, Nuclear Engineering and Design, submitted (under review).</td></tr>
</table>
</html>"));
      end PartialIvanovskii;

      partial model PartialSAFE30
        "SAFE-30 sodium heat pipe, power ramp-down from the plateau (replaceable heat pipe)"

        // --- Import libraries ---
        import SI = Modelica.Units.SI;
        constant Real pi = Modelica.Constants.pi;

        // --- Case data ---
        parameter SI.Temperature T_amb(displayUnit="K") = 296 "Radiative sink (room)";
        parameter Real emissivity = 0.4 "Emissivity of the radiating surfaces ([H]; [VD])";
        parameter Real F_evap_clad = 0.25 "Fraction of the evaporator cladding that radiates (as in the ATHOS 1.0 tests)";
        parameter SI.Temperature T_guess(displayUnit="K") = 900 "Initial guess of the steady state (plateau ~900 K)";

        // --- Heat pipe ([H] Table 4; [VD] Table 3) ---
        replaceable ATHOS.Components.BaseClasses.PartialHeatPipe HP(
          redeclare package Medium = ATHOS.Media.Sodium,
          Dwick_i=0.0174,
          Dwick_o=0.0207,
          Dclad_i=0.0221,
          Dclad_o=0.0254,
          Lev=0.43,
          Lad=0,
          Lcon=0.77,
          n_ev=86,
          n_ad=0,
          n_con=154,
          nR_wick=2,
          nR_gap=2,
          nR_clad=2,
          n_HP=1,
          Top=900,
          T_start=T_guess,
          steadyState_init=true,
          g_x=0,
          kclad=20,
          cclad=490,
          rhoclad=8000,
          kwick=20,
          cwick=490,
          rhowick=8000,
          wick(
            wickType=ATHOS.Wicks.WickType.Annular,
            porosity_screen=0.807308741,
            poreRadiusDefinition=ATHOS.Wicks.PoreRadiusDefinition.UserDefined,
            r_eff_user=47e-6,
            K_screen=1e-10)) "Heat pipe (redeclared by the concrete tests)"
          annotation (Placement(transformation(extent={{-40,-20},{40,20}})));

        // --- Heater: four cartridge heaters homogenised into one annulus ([H] Fig. 10b) ---
        ATHOS.Auxiliary.HollowCylinderHeater heater(
          T_start=T_guess,
          SteadyState_init=true,
          L_tot=HP.Lev,
          nZ=HP.n_ev,
          nR=4,
          R_in=HP.Rclad_o,
          R_ext=2.84e-2,
          rho_nom=3697,
          c_nom=641,
          k_nom=77)
          "Equivalent heater annulus; outer surface adiabatic (unconnected)"
          annotation (Placement(transformation(extent={{-100,40},{-80,60}})));

        // --- Heater power: evaporator curve of [VD] Fig. 14 (= [H] Fig. 9) ---
        Modelica.Blocks.Sources.CombiTimeTable table_Qin(
          table=[
            286.45891799692623, 0;
            625.0003725290155, 0;
            885.4170288476536, -1.592332361446006;
            1197.9172151121618, 15.923566588804528;
            1380.2080798066434, 76.43316822113063;
            1614.5834678576994, 125.7962003489901;
            1770.8330642846, 178.34389719974203;
            1953.1249223897878, 195.8598568935784;
            2187.5003104408447, 256.3694585259045;
            2395.8334368136148, 249.99988610577634;
            2604.1665631863843, 273.88523598898325;
            2838.5419512374415, 289.8088025777878;
            3020.832815931924, 273.88523598898325;
            3307.292727339557, 272.29302511470894;
            3697.917711817515, 296.1783749979158;
            4010.416904671314, 310.5095484816883;
            4244.792292722373, 358.2802482481019;
            4557.291485576172, 374.2038148369063;
            4869.792665251388, 406.0509480145153;
            5156.250589837607, 453.821647780929;
            5468.749782691408, 507.96179848029874;
            5651.042634207302, 562.1018884360826;
            5937.500558793524, 592.3566892522456;
            6093.750155220422, 614.6497067740063;
            6354.166811539061, 640.1273890186591;
            6718.7505277494365, 679.9363054906705;
            7057.290988870818, 718.1528592294427;
            7343.750900278454, 748.4076600456058;
            7682.291361399833, 785.031790307553;
            7994.7925410750495, 842.3566968451937;
            8385.417525553006, 888.5349731347824;
            8802.083778298545, 904.4585397235869;
            9401.040895738566, 944.2675169391841;
            9869.79167184068, 968.1528668223909;
            10260.416656318639, 980.8916927588209;
            10677.082909064175, 974.5223025694506;
            11041.666625274554, 974.5223025694506;
            11432.291609752514, 996.8152593476254;
            11822.91659423047, 1007.3694205611632;
            12083.333250549105, 1006.3694205611632;
            12447.916966759482, 1004.7770426420277;
            12708.333623078122, 958.5987359806461;
            12890.624487772602, 953.8216629668254;
            13177.082412358823, 910.828021028336;
            13411.457800409878, 874.2038300228029;
            13671.874456728516, 818.471346961987;
            13984.375636403736, 788.216576517617;
            14140.625232830635, 734.0764258182472;
            14375.00062088169, 660.8280134353878;
            14661.458545467913, 587.5796314243214;
            14999.999006589293, 585.9872383192894;
            15260.41566290793, 515.923581774701;
            15494.791050958987, 469.74521436973345;
            15781.248975545208, 412.4203989474716;
            16067.70888695284, 334.3948983648951;
            16197.917215112162, 294.58598189288375;
            16484.37513969838, 243.6305566599921;
            16692.707272660442, 179.936290304774;
            17005.208452335657, 122.6114141389262;
            17239.583840386713, 52.54781833792372;
            17473.957241616357, 7.961783294402377;
            17708.332629667413, -3.1846647228922382;
            18098.957614145373, -3.1846647228922382;
            18723.957986674388, -1.592332361446006;
            19192.70677595509, -1.592332361446006],
          smoothness=Modelica.Blocks.Types.Smoothness.ContinuousDerivative,
          extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint) "Heater power [W] vs time [s]"
          annotation (Placement(transformation(extent={{-150,46},{-130,66}})));

        // --- Radiative losses towards the room ---
        Modelica.Thermal.HeatTransfer.Components.BodyRadiation evapLoss[HP.n_ev](
          each Gr=F_evap_clad*emissivity*2*pi*HP.Rclad_o*HP.dx_ev) "Evaporator cladding radiation"
          annotation (Placement(transformation(extent={{-30,40},{-10,60}})));
        Modelica.Thermal.HeatTransfer.Sources.FixedTemperature ambientEv[HP.n_ev](each T=T_amb)
          "Room seen by the evaporator cladding"
          annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=180, origin={10,50})));
        Modelica.Thermal.HeatTransfer.Components.BodyRadiation condLoss[HP.n_con](
          each Gr=emissivity*2*pi*HP.Rclad_o*HP.dx_con) "Condenser radiation"
          annotation (Placement(transformation(extent={{60,-32},{80,-12}})));
        Modelica.Thermal.HeatTransfer.Sources.FixedTemperature ambientCon[HP.n_con](each T=T_amb)
          "Room seen by the condenser"
          annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=180, origin={100,-22})));

        // --- Thermocouples on the outer cladding ([H] Sec. 3.4) ---
        parameter SI.Length x_TC[5] = {0.216, 0.508, 0.711, 0.914, 1.090} "TC distances from the evaporator end cap";
        SI.Temperature T_TC[5](each displayUnit="K") = {Modelica.Math.Vectors.interpolate(HP.x, HP.T_o, x_TC[i]) for i in 1:5}
          "TC1..TC5: outer cladding surface temperature at x_TC, linear between the cell centres (independent of where the
     cell faces fall)";
        SI.Power Q_in = table_Qin.y[1] "Heater power";
        SI.HeatFlowRate Q_rad = sum(condLoss.Q_flow) + sum(evapLoss.Q_flow) "Total radiated power";

        // --- Experimental data ([VD]), as digitised from [H] ---
        parameter Real TC1_exp[12, 2] = [
          8121.6, 862.09;
          8648.6, 870.30;
          9040.5, 878.79;
          9648.6, 887.00;
          10081.1, 891.99;
          10648.6, 898.05;
          11040.5, 899.80;
          11520.3, 901.95;
          11952.7, 902.09;
          12452.7, 901.82;
          12925.7, 895.89;
          13473.0, 882.96]
          "TC1 measured: time [s], temperature [K]";
        parameter Real TC2_exp[16, 2] = [
          8168.9, 853.87;
          8554.1, 860.07;
          8804.1, 870.71;
          9148.6, 874.61;
          9581.1, 878.52;
          9831.1, 882.69;
          10175.7, 888.75;
          10898.6, 894.01;
          11358.1, 895.89;
          11723.0, 896.30;
          12182.4, 897.64;
          12493.2, 900.07;
          12837.8, 892.39;
          13310.8, 890.10;
          13594.6, 879.06;
          13905.4, 868.01]
          "TC2 measured: time [s], temperature [K]";
        parameter Real TC3_exp[15, 2] = [
          8027.0, 857.80;
          8337.8, 863.87;
          8648.6, 871.02;
          9047.3, 877.09;
          9418.9, 881.00;
          9723.0, 881.14;
          10033.8, 887.21;
          10432.4, 892.07;
          10797.3, 898.28;
          11243.2, 900.03;
          11770.3, 901.78;
          12513.5, 902.19;
          12878.4, 892.07;
          13351.4, 885.05;
          13628.4, 872.77]
          "TC3 measured: time [s], temperature [K]";
        parameter Real TC4_exp[17, 2] = [
          8256.8, 857.93;
          8601.4, 864.00;
          8925.7, 872.91;
          9297.3, 876.82;
          9716.2, 879.12;
          10033.8, 884.65;
          10445.9, 894.09;
          10871.6, 898.14;
          11243.2, 898.01;
          11723.0, 903.94;
          12250.0, 901.92;
          12547.3, 897.74;
          12918.9, 891.80;
          13297.3, 882.76;
          13574.3, 875.07;
          13716.2, 869.81;
          13905.4, 860.22]
          "TC4 measured: time [s], temperature [K]";
        parameter Real TC5_exp[16, 2] = [
          8236.5, 863.70;
          8527.0, 871.11;
          8824.3, 874.88;
          9148.6, 879.19;
          9513.5, 880.94;
          9831.1, 881.21;
          10128.4, 889.83;
          10527.0, 894.01;
          10918.9, 889.56;
          11277.0, 889.70;
          11675.7, 884.98;
          12148.6, 884.58;
          12540.5, 886.73;
          12979.7, 878.79;
          13418.9, 866.40;
          13770.3, 851.58]
          "TC5 measured: time [s], temperature [K]";
      equation
        connect(table_Qin.y[1], heater.Q_in)
          annotation (Line(points={{-129,56},{-102,56}}, color={0,0,127}));
        connect(heater.portInner, HP.EvaporatorPort)
          annotation (Line(points={{-100,50},{-106,50},{-106,30},{-43.5,30},{-43.5,23}}, color={191,0,0}));
        connect(HP.EvaporatorPort, evapLoss.port_a)
          annotation (Line(points={{-43.5,23},{-43.5,50},{-30,50}}, color={191,0,0}));
        connect(evapLoss.port_b, ambientEv.port)
          annotation (Line(points={{-10,50},{0,50}}, color={191,0,0}));
        connect(HP.CondenserPort, condLoss.port_a)
          annotation (Line(points={{43.5,-22.5},{52,-22.5},{52,-22},{60,-22}}, color={191,0,0}));
        connect(condLoss.port_b, ambientCon.port)
          annotation (Line(points={{80,-22},{90,-22}}, color={191,0,0}));

        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-160,-60},{120,80}})),
          Documentation(info="<html>
<p><b>Reference:</b> SAFE-30 single test module [VD]; geometry and boundary conditions as [H] Sec. 3.4.</p>
<p><b>Setup:</b> sodium heat pipe 1.2 m long (evaporator 43 cm, condenser 77 cm), heated by four cartridge heaters (one equivalent annulus) and radiating in a vacuum chamber towards 296 K; five thermocouples on the outer wall. The run starts at steady state on the high-power plateau (11432 s) and follows the power ramp-down to 14000 s.</p>
<p><b>Objective:</b> thermocouple temperatures <code>T_TC</code> against the measurements <code>TC1_exp</code> ... <code>TC5_exp</code>.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[VD]</td>
    <td valign=\"top\">M.K. Van Dyke, J.J. Martin, M.G. Houts, <em>Overview of Non-nuclear Testing of the Safe, Affordable 30-kW Fission Engine, Including End-to-End Demonstrator Testing</em>, NASA/TM-2003-212930, 2003.</td></tr>
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
</table>
</html>"));
      end PartialSAFE30;

      partial model PartialSAFE30Startup
        "SAFE-30 sodium heat pipe, frozen startup and shutdown (replaceable heat pipe)"

        // --- Import libraries ---
        import SI = Modelica.Units.SI;
        constant Real pi = Modelica.Constants.pi;

        // --- Case data ---
        parameter SI.Temperature T0(displayUnit="K") = 296 "Initial temperature of heat pipe and heater (room)";
        parameter SI.Temperature T_amb(displayUnit="K") = 296 "Radiative sink (room)";
        parameter Real emissivity = 0.4
          "Emissivity of the radiating surfaces at T_eps_ref ([H]; [VD])";
        parameter Real F_evap_clad = 0.25 "Fraction of the evaporator cladding that radiates (as in the ATHOS 1.0 tests)";
        parameter Real n_eps = 1
          "Temperature exponent of the emissivity, eps(T) = emissivity*(T/T_eps_ref)^n_eps. CALIBRATION (default 1): the
     late shutdown of [VD] Fig. 15 implies eps_eff ~0.19 at ~450 K, the full-power balance ~0.4 at ~900 K. 0 = constant
     emissivity ([H])";
        parameter SI.Temperature T_eps_ref(displayUnit="K") = 900 "Reference temperature at which eps = emissivity";
        parameter Real C_heater_factor = 0.4
          "CALIBRATION (default 0.4): multiplier of the heat capacity of the heater annulus. The table power ([VD] Fig. 14
     'Evaporator' = [H] Fig. 9) already excludes the heat stored in heaters and fuel tubes, so the full capacity
     (factor 1, as [H]) counts that storage twice and delays the heat-up; 0.4 gave the best match of the
     550 K crossing times. Not a physical value"
          annotation (Dialog(group="Heater"));
        parameter Boolean pool = false
          "Condenser pool from the sodium inventory ([H] Sec. 2.7; [VD]: ~10 cm pool at 850 K)"
          annotation (Evaluate=true);
        parameter SI.Mass m_Na = 0.1453 "Sodium inventory ([H] Table 4; [VD] Table 3)";

        // --- Heat pipe ([H] Table 4; [VD] Table 3) ---
        replaceable ATHOS.Components.BaseClasses.PartialHeatPipe HP(
          redeclare package Medium = ATHOS.Media.Sodium,
          Dwick_i=0.0174,
          Dwick_o=0.0207,
          Dclad_i=0.0221,
          Dclad_o=0.0254,
          Lev=0.43,
          Lad=0,
          Lcon=0.77,
          n_ev=20,
          n_ad=0,
          n_con=30,
          nR_wick=2,
          nR_gap=2,
          nR_clad=2,
          n_HP=1,
          Top=900,
          T_start=T0,
          steadyState_init=false,
          g_x=0,
          poolModel=pool,
          m_fluid=m_Na,
          kclad=20,
          cclad=490,
          rhoclad=8000,
          kwick=20,
          cwick=490,
          rhowick=8000,
          wick(
            wickType=ATHOS.Wicks.WickType.Annular,
            porosity_screen=0.807308741,
            poreRadiusDefinition=ATHOS.Wicks.PoreRadiusDefinition.UserDefined,
            r_eff_user=47e-6,
            K_screen=1e-10))
          "Heat pipe (redeclared by the concrete tests with startup = true)"
          annotation (Placement(transformation(extent={{-40,-20},{40,20}})));

        // --- Heater: four cartridge heaters homogenised into one annulus ([H] Fig. 10b) ---
        ATHOS.Auxiliary.HollowCylinderHeater heater(
          T_start=T0,
          SteadyState_init=false,
          L_tot=HP.Lev,
          nZ=HP.n_ev,
          nR=4,
          R_in=HP.Rclad_o,
          R_ext=2.84e-2,
          rho_nom=C_heater_factor*3697,
          c_nom=641,
          k_nom=77)
          "Equivalent heater annulus (capacity scaled by C_heater_factor); outer surface adiabatic (unconnected)"
          annotation (Placement(transformation(extent={{-100,40},{-80,60}})));

        // --- Heater power: evaporator curve of [VD] Fig. 14 (= [H] Fig. 9), from t = 0 ---
        Modelica.Blocks.Sources.CombiTimeTable table_Qin(
          table=[
            286.45891799692623, 0;
            625.0003725290155, 0;
            885.4170288476536, -1.592332361446006;
            1197.9172151121618, 15.923566588804528;
            1380.2080798066434, 76.43316822113063;
            1614.5834678576994, 125.7962003489901;
            1770.8330642846, 178.34389719974203;
            1953.1249223897878, 195.8598568935784;
            2187.5003104408447, 256.3694585259045;
            2395.8334368136148, 249.99988610577634;
            2604.1665631863843, 273.88523598898325;
            2838.5419512374415, 289.8088025777878;
            3020.832815931924, 273.88523598898325;
            3307.292727339557, 272.29302511470894;
            3697.917711817515, 296.1783749979158;
            4010.416904671314, 310.5095484816883;
            4244.792292722373, 358.2802482481019;
            4557.291485576172, 374.2038148369063;
            4869.792665251388, 406.0509480145153;
            5156.250589837607, 453.821647780929;
            5468.749782691408, 507.96179848029874;
            5651.042634207302, 562.1018884360826;
            5937.500558793524, 592.3566892522456;
            6093.750155220422, 614.6497067740063;
            6354.166811539061, 640.1273890186591;
            6718.7505277494365, 679.9363054906705;
            7057.290988870818, 718.1528592294427;
            7343.750900278454, 748.4076600456058;
            7682.291361399833, 785.031790307553;
            7994.7925410750495, 842.3566968451937;
            8385.417525553006, 888.5349731347824;
            8802.083778298545, 904.4585397235869;
            9401.040895738566, 944.2675169391841;
            9869.79167184068, 968.1528668223909;
            10260.416656318639, 980.8916927588209;
            10677.082909064175, 974.5223025694506;
            11041.666625274554, 974.5223025694506;
            11432.291609752514, 996.8152593476254;
            11822.91659423047, 1007.3694205611632;
            12083.333250549105, 1006.3694205611632;
            12447.916966759482, 1004.7770426420277;
            12708.333623078122, 958.5987359806461;
            12890.624487772602, 953.8216629668254;
            13177.082412358823, 910.828021028336;
            13411.457800409878, 874.2038300228029;
            13671.874456728516, 818.471346961987;
            13984.375636403736, 788.216576517617;
            14140.625232830635, 734.0764258182472;
            14375.00062088169, 660.8280134353878;
            14661.458545467913, 587.5796314243214;
            14999.999006589293, 585.9872383192894;
            15260.41566290793, 515.923581774701;
            15494.791050958987, 469.74521436973345;
            15781.248975545208, 412.4203989474716;
            16067.70888695284, 334.3948983648951;
            16197.917215112162, 294.58598189288375;
            16484.37513969838, 243.6305566599921;
            16692.707272660442, 179.936290304774;
            17005.208452335657, 122.6114141389262;
            17239.583840386713, 52.54781833792372;
            17473.957241616357, 7.961783294402377;
            17708.332629667413, -3.1846647228922382;
            18098.957614145373, -3.1846647228922382;
            18723.957986674388, -1.592332361446006;
            19192.70677595509, -1.592332361446006],
          smoothness=Modelica.Blocks.Types.Smoothness.ContinuousDerivative,
          extrapolation=Modelica.Blocks.Types.Extrapolation.HoldLastPoint) "Heater power [W] vs time [s]"
          annotation (Placement(transformation(extent={{-150,46},{-130,66}})));

        // --- Radiative losses towards the room ---
        ATHOS.Auxiliary.GreyRadiation evapLoss[HP.n_ev](
          each Gr_ref=F_evap_clad*emissivity*2*pi*HP.Rclad_o*HP.dx_ev,
          each n_eps=n_eps,
          each T_ref=T_eps_ref) "Evaporator cladding radiation"
          annotation (Placement(transformation(extent={{-30,40},{-10,60}})));
        Modelica.Thermal.HeatTransfer.Sources.FixedTemperature ambientEv[HP.n_ev](each T=T_amb)
          "Room seen by the evaporator cladding"
          annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=180, origin={10,50})));
        ATHOS.Auxiliary.GreyRadiation condLoss[HP.n_con](
          each Gr_ref=emissivity*2*pi*HP.Rclad_o*HP.dx_con,
          each n_eps=n_eps,
          each T_ref=T_eps_ref) "Condenser radiation"
          annotation (Placement(transformation(extent={{60,-32},{80,-12}})));
        Modelica.Thermal.HeatTransfer.Sources.FixedTemperature ambientCon[HP.n_con](each T=T_amb)
          "Room seen by the condenser"
          annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=180, origin={100,-22})));

        // --- Thermocouples on the outer cladding ([H] Sec. 3.4; [VD] Fig. 13) ---
        parameter SI.Length x_TC[5] = {0.216, 0.508, 0.711, 0.914, 1.090} "TC distances from the evaporator end cap";
        SI.Temperature T_TC[5](each displayUnit="K") = {Modelica.Math.Vectors.interpolate(HP.x, HP.T_o, x_TC[i]) for i in 1:5}
          "TC1..TC5: outer cladding surface temperature at x_TC, linear between the cell centres (independent of where the
     cell faces fall)";
        SI.Power Q_in = table_Qin.y[1] "Heater power";
        SI.HeatFlowRate Q_rad = sum(condLoss.Q_flow) + sum(evapLoss.Q_flow) "Total radiated power";

        // --- Startup front: crossing times of a TC temperature ---
        parameter SI.Temperature T_cross(displayUnit="K") = 550 "Temperature of the crossing times";
        parameter SI.Time t_cross_exp[5] = {2870, 3636, 4129, 4631, 5123}
          "Measured times at which TC1..TC5 exceed 550 K (pixel reading of [VD] Fig. 15 on the 550 K line,
     x scale 18.25 s/px)";
        discrete SI.Time t_cross[5](each start=0, each fixed=true)
          "Simulated times of the last upward crossing of T_cross by TC1..TC5 (0 = not reached yet); compare with t_cross_exp";

      equation
        for i in 1:5 loop
          when T_TC[i] > T_cross then
            t_cross[i] = time;
          end when;
        end for;
        connect(table_Qin.y[1], heater.Q_in)
          annotation (Line(points={{-129,56},{-102,56}}, color={0,0,127}));
        connect(heater.portInner, HP.EvaporatorPort)
          annotation (Line(points={{-100,50},{-106,50},{-106,30},{-43.5,30},{-43.5,23}}, color={191,0,0}));
        connect(HP.EvaporatorPort, evapLoss.port_a)
          annotation (Line(points={{-43.5,23},{-43.5,50},{-30,50}}, color={191,0,0}));
        connect(evapLoss.port_b, ambientEv.port)
          annotation (Line(points={{-10,50},{0,50}}, color={191,0,0}));
        connect(HP.CondenserPort, condLoss.port_a)
          annotation (Line(points={{43.5,-22.5},{52,-22.5},{52,-22},{60,-22}}, color={191,0,0}));
        connect(condLoss.port_b, ambientCon.port)
          annotation (Line(points={{80,-22},{90,-22}}, color={191,0,0}));

        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-160,-60},{120,80}})),
          Documentation(info="<html>
<p><b>Reference:</b> SAFE-30 single test module [VD]; geometry and boundary conditions as [H] Sec. 3.4.</p>
<p><b>Setup:</b> sodium heat pipe 1.2 m long (evaporator 43 cm, condenser 77 cm), heated by four cartridge heaters (one equivalent annulus) and radiating in a vacuum chamber towards 296 K; five thermocouples on the outer wall. Whole test from the frozen state at 296 K: startup, plateau and shutdown (0-19200 s), with the frozen-startup option of the heat pipe and, optionally, the condenser pool (<code>pool</code>).</p>
<p><b>Objective:</b> times at which the thermocouples reach 550 K (<code>t_cross</code>) against the experiment (<code>t_cross_exp</code>), and the temperature histories.</p>
<p><b>Note:</b> heater heat capacity and emissivity are calibrated (<code>C_heater_factor</code> = 0.4, <code>n_eps</code> = 1, not physical values); <code>C_heater_factor</code> = 1 and <code>n_eps</code> = 0 give the conditions of [H].</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[VD]</td>
    <td valign=\"top\">M.K. Van Dyke, J.J. Martin, M.G. Houts, <em>Overview of Non-nuclear Testing of the Safe, Affordable 30-kW Fission Engine, Including End-to-End Demonstrator Testing</em>, NASA/TM-2003-212930, 2003.</td></tr>
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
</table>
</html>"));
      end PartialSAFE30Startup;

      partial model PartialINLPotassium
        "INL Special Purpose Reactor potassium heat pipe with air cooling (replaceable heat pipe)"
        import SI = Modelica.Units.SI;

        // --- Case data ([St], INL SPR, single heat pipe) ---
        parameter Real Q_profile[40] = {59.8475, 68.3475, 76.3475, 83.8475, 90.8475, 97.3475, 103.3475, 108.8475, 113.8475, 118.3475,
          122.3475, 125.8475, 128.8475, 131.3475, 133.3475, 134.8475, 135.8475, 136.3475, 136.3475, 135.8475, 134.8475,
          133.3475, 131.3475, 128.8475, 125.8475, 122.3475, 118.3475, 113.8475, 108.8475, 103.3475, 97.3475, 90.8475,
          83.8475, 76.3475, 68.3475, 59.8475, 50.8475, 41.3475, 31.3475, 20.8475}
          "Evaporator power profile of the reference report (annex data, three repeated points removed) [W per cell]";
        parameter Real scalingFactor = 1.1019 "Scaling of the profile to the 4500 W of the reference (sum(Q_profile) = 4083.9 W)";
        parameter SI.ThermalConductivity k_solid = 23.9 "Conductivity of cladding and wick solid (ATHOS 1.0 network test)";
        parameter SI.CoefficientOfHeatTransfer h_air = 362
          "Air-side heat transfer coefficient referred to the heat-pipe outer surface (ATHOS 1.0 tests; the text of [ATHOS] reports
     360 W/(m2 K), tuned from the nominal 326)";
        parameter SI.MassFlowRate m_air = 20.12e-3 "Air mass flow rate (reference report, Appendix E)";
        parameter SI.Temperature T_air_in(displayUnit="K") = 725 "Air inlet temperature";
        parameter Boolean steadyState_init = true
          "true: heat pipe and air channel start at the coupled steady state; false: heat pipe from T_start, air from T_air_in";

        // --- Heat pipe (reference report; Annular wick: 1 mm wick + 0.7 mm liquid annulus) ---
        replaceable ATHOS.Components.BaseClasses.PartialHeatPipe HP(
          redeclare package Medium = ATHOS.Media.Potassium,
          n_HP=1,
          Top=960,
          T_start=960,
          steadyState_init=steadyState_init,
          g_x=0,
          Dwick_i=0.006175*2,
          Dwick_o=0.007175*2,
          Dclad_i=0.007875*2,
          Dclad_o=0.008875*2,
          Lev=1.5,
          Lad=0.3,
          Lcon=2.1,
          n_ev=size(Q_profile, 1),
          n_ad=10,
          n_con=50,
          nR_wick=2,
          nR_gap=2,
          nR_clad=2,
          kclad=k_solid,
          kwick=k_solid,
          wick(
            wickType=ATHOS.Wicks.WickType.Annular,
            porosity_screen=0.706,
            poreRadiusDefinition=ATHOS.Wicks.PoreRadiusDefinition.UserDefined,
            r_eff_user=15e-6,
            K_screen=1e-11)) "Heat pipe (redeclared by the concrete tests)"
          annotation (Placement(transformation(extent={{-36,-14},{40,34}})));

        // --- Heating ---
        Modelica.Thermal.HeatTransfer.Sources.FixedHeatFlow fixedHeatFlow[size(Q_profile, 1)](
          Q_flow=scalingFactor*Q_profile) "Evaporator power profile, one source per evaporator cell"
          annotation (Placement(transformation(extent={{-74,12},{-54,32}})));

        // --- Cooling channel ---
        inner Modelica.Fluid.System system(
          T_ambient(displayUnit="K") = T_air_in,
          T_start=T_air_in,
          energyDynamics=if steadyState_init then Modelica.Fluid.Types.Dynamics.SteadyStateInitial else Modelica.Fluid.Types.Dynamics.DynamicFreeInitial)
          "energyDynamics, and massDynamics with it, of the air channel"
          annotation (Placement(transformation(extent={{54,4},{74,24}})));
        Modelica.Fluid.Sources.MassFlowSource_T airInlet(
          redeclare package Medium = Modelica.Media.Air.DryAirNasa,
          use_m_flow_in=false,
          use_T_in=false,
          m_flow=m_air,
          T(displayUnit="K") = T_air_in,
          nPorts=1) "Air inlet"
          annotation (Placement(transformation(extent={{-50,-48},{-30,-28}})));
        Modelica.Fluid.Pipes.DynamicPipe pipe(
          redeclare package Medium = Modelica.Media.Air.DryAirNasa,
          length=HP.Lcon,
          diameter=5e-2,
          nNodes=HP.n_con,
          use_HeatTransfer=true,
          redeclare model HeatTransfer =
              Modelica.Fluid.Pipes.BaseClasses.HeatTransfer.ConstantFlowHeatTransfer (
              k=0, alpha0=h_air/(pipe.diameter/HP.Dclad_o)))
          "Air channel along the condenser; alpha0 is rescaled so that h_air acts on the heat-pipe outer surface"
          annotation (Placement(transformation(extent={{-14,-48},{6,-28}})));
        Modelica.Fluid.Sources.Boundary_pT airOutlet(redeclare package Medium = Modelica.Media.Air.DryAirNasa, nPorts=1)
          "Air outlet"
          annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=180, origin={34,-38})));

        // --- Post-processing (averages of the [ATHOS] Table) ---
        SI.HeatFlowRate Q_in = sum(fixedHeatFlow.Q_flow) "Power to the evaporator";
        SI.Temperature T_vapor_avg = sum(HP.T)/HP.n "Vapour temperature averaged over the whole length";
        SI.Temperature T_surf_ev_avg = sum(HP.T_o[1:HP.n_ev])/HP.n_ev "Outer surface temperature averaged over the evaporator";
        SI.Temperature T_surf_con_avg = sum(HP.T_o[HP.n_ev + HP.n_ad + 1:HP.n])/HP.n_con
          "Outer surface temperature averaged over the condenser";

      equation
        connect(fixedHeatFlow.port, HP.EvaporatorPort)
          annotation (Line(points={{-54,22},{-40,22},{-40,32.08},{-39.325,32.08}}, color={191,0,0}));
        connect(airInlet.ports[1], pipe.port_a)
          annotation (Line(points={{-30,-38},{-14,-38}}, color={0,127,255}));
        connect(HP.CondenserPort, pipe.heatPorts)
          annotation (Line(points={{43.325,-11.6},{48,-11.6},{48,-24},{-3.9,-24},{-3.9,-33.6}}, color={191,0,0}));
        connect(pipe.port_b, airOutlet.ports[1])
          annotation (Line(points={{6,-38},{24,-38}}, color={0,127,255}));

        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-80,-60},{80,40}})),
          Documentation(info="<html>
<p><b>Reference:</b> INL Special Purpose Reactor design study, [St] (reference calculation, no experiment).</p>
<p><b>Setup:</b> potassium heat pipe 3.9 m long (evaporator 1.5 m, adiabatic 0.3 m, condenser 2.1 m), heated with the axial power profile of the reference scaled to 4500 W and cooled by an air channel along the condenser (inlet 725 K). Steady state.</p>
<p><b>Objective:</b> vapour and wall temperature profiles and the mean temperatures <code>T_vapor_avg</code>, <code>T_surf_ev_avg</code>, <code>T_surf_con_avg</code> against the reference calculation.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[St]</td>
    <td valign=\"top\">J.W. Sterbentz, J.E. Werner, A.J. Hummel, J.C. Kennedy, R.C. O'Brien, A.M. Dion, R.N. Wright, K.P. Ananth, <em>Preliminary Assessment of Two Alternative Core Design Concepts for the Special Purpose Reactor</em>, Idaho National Laboratory, 2017. <a href=\"https://doi.org/10.2172/1413987\">doi:10.2172/1413987</a></td></tr>
<tr><td valign=\"top\">[ATHOS]</td>
    <td valign=\"top\">L. Tutolo, R. Boccelli, S. Lorenzi, <em>A Multi-Fidelity Object-Oriented Modelica Library for Liquid-Metal Heat Pipes in Space Nuclear Systems</em>, Nuclear Engineering and Design, submitted (under review).</td></tr>
</table>
</html>"));
      end PartialINLPotassium;
      annotation (Documentation(info="<html>
<p>Partial benches shared by the tests that run the same case with different heat pipes.</p>
</html>"));
    end BaseClasses;

    package ResistanceNetwork "Tests of Components.ResistanceNetwork.HeatPipeResistanceNetwork"
      extends Modelica.Icons.ExamplesPackage;

      model Ivanovskii_ResistanceNetwork
        "Ivanovskii heat pipe, 615 W: resistance-network heat pipe"
        extends Modelica.Icons.Example;

        // --- Import libraries ---
        import SI = Modelica.Units.SI;

        // --- Case data ([H] Sec. 3.3) ---
        parameter SI.Power Q = 615 "Power, applied uniformly on the outer surface of the liquid layer in the evaporator";
        parameter SI.CoefficientOfHeatTransfer h_conv = 95.4
          "Condenser convection coefficient ([H]: 95.4 W/(m2 K), by trial and error to match the operating temperature)";
        parameter SI.Temperature T_inf(displayUnit="K") = 300 "External temperature of the convection";

        // --- Heat pipe ([H] Table 3; cladding neglected as in [H]) ---
        ATHOS.Components.ResistanceNetwork.HeatPipeResistanceNetwork HP(
          redeclare package Medium = ATHOS.Media.Sodium,
          Dwick_i=0.014,
          Dwick_o=0.014 + 2*0.4e-3,
          Dclad_i=0.014 + 2*0.4e-3 + 2*0.5e-3,
          Dclad_o=0.014 + 2*0.4e-3 + 2*0.5e-3,
          Lev=0.10,
          Lad=0.05,
          Lcon=0.25,
          n_ev=20,
          n_ad=10,
          n_con=50,
          n_HP=1,
          Top=823,
          g_x=0,
          wick(
            wickType=ATHOS.Wicks.WickType.Annular,
            porosity_screen=0.33,
            poreRadiusDefinition=ATHOS.Wicks.PoreRadiusDefinition.UserDefined,
            r_eff_user=0.45e-3,
            K_screen=1e-9)) "Heat pipe: steady resistance network"
          annotation (Placement(transformation(extent={{-32,-20},{32,20}})));

        // --- Source and sink ---
        Modelica.Thermal.HeatTransfer.Sources.FixedHeatFlow fixedHeatFlow[HP.n_ev](
          each Q_flow=Q/HP.n_ev) "Uniform heat input on the evaporator"
          annotation (Placement(transformation(extent={{-100,8},{-80,28}})));
        Modelica.Thermal.HeatTransfer.Components.Convection convection[HP.n_con]
          "Condenser convection, one element per condenser cell"
          annotation (Placement(transformation(extent={{50,-28},{70,-8}})));
        Modelica.Blocks.Sources.Constant const[HP.n_con](
          each k=h_conv*Modelica.Constants.pi*HP.Dclad_o*HP.dx_con)
          "Thermal conductance h*pi*D_o*dx of each condenser cell"
          annotation (Placement(transformation(extent={{20,20},{40,40}})));
        Modelica.Thermal.HeatTransfer.Sources.FixedTemperature fixedTemperature[HP.n_con](
          each T(displayUnit="K") = T_inf) "Ambient of the convection"
          annotation (Placement(transformation(
              extent={{-10,-10},{10,10}},
              rotation=180,
              origin={100,-18})));

        // --- Experimental data, [H] Fig. 8 (digitized from [Iv]) ---
        parameter SI.Length x_exp[11] = {0.0033846, 0.0232308, 0.0421538, 0.0624615, 0.0832308, 0.1026154,
          0.1552308, 0.2041538, 0.2530769, 0.3010769, 0.3527693} "Axial position of the measurements";
        parameter SI.Temperature T_exp[11](each displayUnit="K") = {827.0531, 826.9342, 825.5414, 823.7410, 821.5329,
          817.9490, 817.1507, 819.5456, 820.9554, 822.1444, 823.1635} "Measured vapour temperature";

        // --- Post-processing ---
        SI.Length x[HP.n] = HP.x "Cell centres";
        SI.Temperature T_vap[HP.n] = HP.T "Vapour temperature";
        SI.Temperature T_mod_at_exp[11] = {Modelica.Math.Vectors.interpolate(HP.x, T_vap, x_exp[i]) for i in 1:11}
          "Model vapour temperature interpolated at the measurement positions";
        SI.TemperatureDifference dT_err[11] = T_mod_at_exp - T_exp "Model - experiment";
        SI.HeatFlowRate Q_out = sum(convection.solid.Q_flow) "Heat removed by the condenser";
        SI.Temperature T_vapor_avg = sum(HP.T)/HP.n "Vapour temperature averaged over the whole length ([ATHOS] Table)";
        SI.Temperature T_surf_ev_avg = sum(HP.T_o[1:HP.n_ev])/HP.n_ev "Outer surface temperature averaged over the evaporator";
        SI.Temperature T_surf_con_avg = sum(HP.T_o[HP.n_ev + HP.n_ad + 1:HP.n])/HP.n_con
          "Outer surface temperature averaged over the condenser";

      equation
        connect(fixedHeatFlow.port, HP.EvaporatorPort)
          annotation (Line(points={{-80,18},{-34.8,18},{-34.8,18.4}}, color={191,0,0}));
        connect(HP.CondenserPort, convection.solid)
          annotation (Line(points={{34.8,-18},{50,-18}}, color={191,0,0}));
        connect(const.y, convection.Gc)
          annotation (Line(points={{41,30},{60,30},{60,-8}}, color={0,0,127}));
        connect(convection.fluid, fixedTemperature.port)
          annotation (Line(points={{70,-18},{90,-18}}, color={191,0,0}));

        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-120,-60},{120,60}})),
          experiment(StopTime=1, Interval=0.1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p><b>Reference:</b> [Iv], experiment as modelled by [H] Sec. 3.3.</p>
<p><b>Setup:</b> case of BaseClasses.PartialIvanovskii with the resistance-network heat pipe (algebraic: the stop time is irrelevant).</p>
<p><b>Objective:</b> mean temperatures <code>T_vapor_avg</code>, <code>T_surf_ev_avg</code>, <code>T_surf_con_avg</code> against Ivanovskii_2Eqs (comparison between models).</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[Iv]</td>
    <td valign=\"top\">M.N. Ivanovskii, V.P. Sorokin, I.V. Yagodkin, <em>The Physical Principles of Heat Pipes</em>, Clarendon Press, Oxford, 1982.</td></tr>
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
<tr><td valign=\"top\">[ATHOS]</td>
    <td valign=\"top\">L. Tutolo, R. Boccelli, S. Lorenzi, <em>A Multi-Fidelity Object-Oriented Modelica Library for Liquid-Metal Heat Pipes in Space Nuclear Systems</em>, Nuclear Engineering and Design, submitted (under review).</td></tr>
</table>
</html>"));
      end Ivanovskii_ResistanceNetwork;

      model INL_ResistanceNetwork
        "INL SPR potassium heat pipe: resistance-network heat pipe"
        extends Modelica.Icons.Example;
        import SI = Modelica.Units.SI;

        // --- Case data ([St], INL SPR, single heat pipe) ---
        parameter Real Q_profile[40] = {59.8475, 68.3475, 76.3475, 83.8475, 90.8475, 97.3475, 103.3475, 108.8475, 113.8475, 118.3475,
          122.3475, 125.8475, 128.8475, 131.3475, 133.3475, 134.8475, 135.8475, 136.3475, 136.3475, 135.8475, 134.8475,
          133.3475, 131.3475, 128.8475, 125.8475, 122.3475, 118.3475, 113.8475, 108.8475, 103.3475, 97.3475, 90.8475,
          83.8475, 76.3475, 68.3475, 59.8475, 50.8475, 41.3475, 31.3475, 20.8475}
          "Evaporator power profile of the reference report (annex data, three repeated points removed) [W per cell]";
        parameter Real scalingFactor = 1.1019 "Scaling of the profile to the 4500 W of the reference (sum(Q_profile) = 4083.9 W)";
        parameter SI.ThermalConductivity k_solid = 23.9 "Conductivity of cladding and wick solid (ATHOS 1.0 network test)";
        parameter SI.CoefficientOfHeatTransfer h_air = 362
          "Air-side heat transfer coefficient referred to the heat-pipe outer surface (ATHOS 1.0 tests; the text of [ATHOS] reports
   360 W/(m2 K), tuned from the nominal 326)";
        parameter SI.MassFlowRate m_air = 20.12e-3 "Air mass flow rate (reference report, Appendix E)";
        parameter SI.Temperature T_air_in(displayUnit="K") = 725 "Air inlet temperature";

        // --- Heat pipe (reference report; Annular wick: 1 mm wick + 0.7 mm liquid annulus) ---
        ATHOS.Components.ResistanceNetwork.HeatPipeResistanceNetwork HP(
          redeclare package Medium = ATHOS.Media.Potassium,
          n_HP=1,
          Top=960,
          g_x=0,
          Dwick_i=0.006175*2,
          Dwick_o=0.007175*2,
          Dclad_i=0.007875*2,
          Dclad_o=0.008875*2,
          Lev=1.5,
          Lad=0.3,
          Lcon=2.1,
          n_ev=size(Q_profile, 1),
          n_ad=10,
          n_con=50,
          kclad=k_solid,
          kwick=k_solid,
          wick(
            wickType=ATHOS.Wicks.WickType.Annular,
            porosity_screen=0.706,
            poreRadiusDefinition=ATHOS.Wicks.PoreRadiusDefinition.UserDefined,
            r_eff_user=15e-6,
            K_screen=1e-11)) "Heat pipe: steady resistance network"
          annotation (Placement(transformation(extent={{-36,-14},{40,34}})));

        // --- Heating ---
        Modelica.Thermal.HeatTransfer.Sources.FixedHeatFlow fixedHeatFlow[size(Q_profile, 1)](
          Q_flow=scalingFactor*Q_profile) "Evaporator power profile, one source per evaporator cell"
          annotation (Placement(transformation(extent={{-74,12},{-54,32}})));

        // --- Cooling channel ---
        inner Modelica.Fluid.System system(T_ambient(displayUnit="K") = T_air_in, T_start=T_air_in)
          annotation (Placement(transformation(extent={{54,4},{74,24}})));
        Modelica.Fluid.Sources.MassFlowSource_T airInlet(
          redeclare package Medium = Modelica.Media.Air.DryAirNasa,
          use_m_flow_in=false,
          use_T_in=false,
          m_flow=m_air,
          T(displayUnit="K") = T_air_in,
          nPorts=1) "Air inlet"
          annotation (Placement(transformation(extent={{-50,-48},{-30,-28}})));
        Modelica.Fluid.Pipes.DynamicPipe pipe(
          redeclare package Medium = Modelica.Media.Air.DryAirNasa,
          length=HP.Lcon,
          diameter=5e-2,
          nNodes=HP.n_con,
          use_HeatTransfer=true,
          redeclare model HeatTransfer =
              Modelica.Fluid.Pipes.BaseClasses.HeatTransfer.ConstantFlowHeatTransfer (
              k=0, alpha0=h_air/(pipe.diameter/HP.Dclad_o)))
          "Air channel along the condenser; alpha0 is rescaled so that h_air acts on the heat-pipe outer surface"
          annotation (Placement(transformation(extent={{-14,-48},{6,-28}})));
        Modelica.Fluid.Sources.Boundary_pT airOutlet(redeclare package Medium = Modelica.Media.Air.DryAirNasa, nPorts=1)
          "Air outlet"
          annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=180, origin={34,-38})));

        // --- Post-processing (averages of the [ATHOS] Table) ---
        SI.HeatFlowRate Q_in = sum(fixedHeatFlow.Q_flow) "Power to the evaporator";
        SI.Temperature T_vapor_avg = sum(HP.T)/HP.n "Vapour temperature averaged over the whole length";
        SI.Temperature T_surf_ev_avg = sum(HP.T_o[1:HP.n_ev])/HP.n_ev "Outer surface temperature averaged over the evaporator";
        SI.Temperature T_surf_con_avg = sum(HP.T_o[HP.n_ev + HP.n_ad + 1:HP.n])/HP.n_con
          "Outer surface temperature averaged over the condenser";

      equation
        connect(fixedHeatFlow.port, HP.EvaporatorPort)
          annotation (Line(points={{-54,22},{-40,22},{-40,32.08},{-39.325,32.08}}, color={191,0,0}));
        connect(airInlet.ports[1], pipe.port_a)
          annotation (Line(points={{-30,-38},{-14,-38}}, color={0,127,255}));
        connect(HP.CondenserPort, pipe.heatPorts)
          annotation (Line(points={{43.325,-11.6},{48,-11.6},{48,-24},{-3.9,-24},{-3.9,-33.6}}, color={191,0,0}));
        connect(pipe.port_b, airOutlet.ports[1])
          annotation (Line(points={{6,-38},{24,-38}}, color={0,127,255}));

        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-80,-60},{80,40}})),
          experiment(StopTime=3000, Interval=10, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p><b>Reference:</b> INL Special Purpose Reactor design study, [St] (reference calculation, no experiment).</p>
<p><b>Setup:</b> potassium heat pipe 3.9 m long (evaporator 1.5 m, adiabatic 0.3 m, condenser 2.1 m), heated with the axial power profile of the reference scaled to 4500 W and cooled by an air channel along the condenser (inlet 725 K). Steady state. Resistance-network heat pipe: only the air channel has dynamics.</p>
<p><b>Objective:</b> mean temperatures <code>T_vapor_avg</code>, <code>T_surf_ev_avg</code>, <code>T_surf_con_avg</code> against the reference calculation and INL_2Eqs.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[St]</td>
    <td valign=\"top\">J.W. Sterbentz, J.E. Werner, A.J. Hummel, J.C. Kennedy, R.C. O'Brien, A.M. Dion, R.N. Wright, K.P. Ananth, <em>Preliminary Assessment of Two Alternative Core Design Concepts for the Special Purpose Reactor</em>, Idaho National Laboratory, 2017. <a href=\"https://doi.org/10.2172/1413987\">doi:10.2172/1413987</a></td></tr>
<tr><td valign=\"top\">[ATHOS]</td>
    <td valign=\"top\">L. Tutolo, R. Boccelli, S. Lorenzi, <em>A Multi-Fidelity Object-Oriented Modelica Library for Liquid-Metal Heat Pipes in Space Nuclear Systems</em>, Nuclear Engineering and Design, submitted (under review).</td></tr>
</table>
</html>"));
      end INL_ResistanceNetwork;

      annotation (Documentation(info="<html>
<p>Validation tests of <a href=\"modelica://ATHOS.Components.ResistanceNetwork.HeatPipeResistanceNetwork\">HeatPipeResistanceNetwork</a>. The benches shared with the other
components are the partial models of <a href=\"modelica://ATHOS.ValidationTests.BaseClasses\">ValidationTests.BaseClasses</a>.</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Test</th><th>Description</th></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.ResistanceNetwork.Ivanovskii_ResistanceNetwork\">Ivanovskii_ResistanceNetwork</a></td><td>Ivanovskii heat pipe, 615 W: resistance-network heat pipe</td></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.ResistanceNetwork.INL_ResistanceNetwork\">INL_ResistanceNetwork</a></td><td>INL SPR potassium heat pipe: resistance-network heat pipe</td></tr>
</table>
</html>"));
    end ResistanceNetwork;

    package Conduction "Tests of Components.Conduction.HeatPipeConduction2D"
      extends Modelica.Icons.ExamplesPackage;

      model Ivanovskii_Conduction
        "Ivanovskii heat pipe, 615 W: conduction-based heat pipe"
        extends Modelica.Icons.Example;

        // --- Import libraries ---
        import SI = Modelica.Units.SI;

        // --- Case data ([H] Sec. 3.3) ---
        parameter SI.Power Q = 615 "Power, applied uniformly on the outer surface of the liquid layer in the evaporator";
        parameter SI.CoefficientOfHeatTransfer h_conv = 95.6
          "Condenser convection coefficient ([ATHOS]: 95.6 W/(m2 K) for the conduction model, tuned to the 823 K level)";
        parameter SI.Temperature T_inf(displayUnit="K") = 300 "External temperature of the convection";

        // --- Heat pipe ([H] Table 3; cladding neglected as in [H]) ---
        ATHOS.Components.Conduction.HeatPipeConduction2D HP(
          redeclare package Medium = ATHOS.Media.Sodium,
          Dwick_i=0.014,
          Dwick_o=0.014 + 2*0.4e-3,
          Dclad_i=0.014 + 2*0.4e-3 + 2*0.5e-3,
          Dclad_o=0.014 + 2*0.4e-3 + 2*0.5e-3,
          Lev=0.10,
          Lad=0.05,
          Lcon=0.25,
          n_ev=20,
          n_ad=10,
          n_con=50,
          nR_wick=2,
          nR_gap=2,
          nR_clad=0,
          n_HP=1,
          T_start=823,
          steadyState_init=true,
          g_x=0,
          dT_melt=1,
          wick(
            wickType=ATHOS.Wicks.WickType.Annular,
            porosity_screen=0.33,
            poreRadiusDefinition=ATHOS.Wicks.PoreRadiusDefinition.UserDefined,
            r_eff_user=0.45e-3,
            K_screen=1e-9)) "Conduction-based heat pipe"
          annotation (Placement(transformation(extent={{-32,-20},{32,20}})));

        // --- Source and sink ---
        Modelica.Thermal.HeatTransfer.Sources.FixedHeatFlow fixedHeatFlow[HP.n_ev](
          each Q_flow=Q/HP.n_ev) "Uniform heat input on the evaporator"
          annotation (Placement(transformation(extent={{-100,8},{-80,28}})));
        Modelica.Thermal.HeatTransfer.Components.Convection convection[HP.n_con]
          "Condenser convection, one element per condenser cell"
          annotation (Placement(transformation(extent={{50,-28},{70,-8}})));
        Modelica.Blocks.Sources.Constant const[HP.n_con](
          each k=h_conv*Modelica.Constants.pi*HP.Dclad_o*HP.dx_con)
          "Thermal conductance h*pi*D_o*dx of each condenser cell"
          annotation (Placement(transformation(extent={{20,20},{40,40}})));
        Modelica.Thermal.HeatTransfer.Sources.FixedTemperature fixedTemperature[HP.n_con](
          each T(displayUnit="K") = T_inf) "Ambient of the convection"
          annotation (Placement(transformation(
              extent={{-10,-10},{10,10}},
              rotation=180,
              origin={100,-18})));

        // --- Experimental data, [H] Fig. 8 (digitized from [Iv]) ---
        parameter SI.Length x_exp[11] = {0.0033846, 0.0232308, 0.0421538, 0.0624615, 0.0832308, 0.1026154,
          0.1552308, 0.2041538, 0.2530769, 0.3010769, 0.3527693} "Axial position of the measurements";
        parameter SI.Temperature T_exp[11](each displayUnit="K") = {827.0531, 826.9342, 825.5414, 823.7410, 821.5329,
          817.9490, 817.1507, 819.5456, 820.9554, 822.1444, 823.1635} "Measured vapour temperature";

        // --- Post-processing ---
        SI.Length x[HP.n] = HP.x "Cell centres";
        SI.Temperature T_vap[HP.n] = HP.T "Vapour temperature";
        SI.Temperature T_mod_at_exp[11] = {Modelica.Math.Vectors.interpolate(HP.x, T_vap, x_exp[i]) for i in 1:11}
          "Model vapour temperature interpolated at the measurement positions";
        SI.TemperatureDifference dT_err[11] = T_mod_at_exp - T_exp "Model - experiment";
        SI.HeatFlowRate Q_out = sum(convection.solid.Q_flow) "Heat removed by the condenser";
        SI.Temperature T_vapor_avg = sum(HP.T)/HP.n "Vapour temperature averaged over the whole length ([ATHOS] Table)";
        SI.Temperature T_surf_ev_avg = sum(HP.T_o[1:HP.n_ev])/HP.n_ev "Outer surface temperature averaged over the evaporator";
        SI.Temperature T_surf_con_avg = sum(HP.T_o[HP.n_ev + HP.n_ad + 1:HP.n])/HP.n_con
          "Outer surface temperature averaged over the condenser";

      equation
        connect(fixedHeatFlow.port, HP.EvaporatorPort)
          annotation (Line(points={{-80,18},{-34.8,18},{-34.8,18.4}}, color={191,0,0}));
        connect(HP.CondenserPort, convection.solid)
          annotation (Line(points={{34.8,-18},{50,-18}}, color={191,0,0}));
        connect(const.y, convection.Gc)
          annotation (Line(points={{41,30},{60,30},{60,-8}}, color={0,0,127}));
        connect(convection.fluid, fixedTemperature.port)
          annotation (Line(points={{70,-18},{90,-18}}, color={191,0,0}));

        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-120,-60},{120,60}})),
          experiment(StopTime=100, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p><b>Reference:</b> [Iv], experiment as modelled by [H] Sec. 3.3. Conduction model after [Y25].</p>
<p><b>Setup:</b> case of BaseClasses.PartialIvanovskii with the conduction-based heat pipe. Steady state.</p>
<p><b>Objective:</b> axial vapour temperature against the measurements.</p>
<p><b>Note:</b> the model has no vapour momentum, so it cannot reproduce the pressure recovery in the condenser.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[Iv]</td>
    <td valign=\"top\">M.N. Ivanovskii, V.P. Sorokin, I.V. Yagodkin, <em>The Physical Principles of Heat Pipes</em>, Clarendon Press, Oxford, 1982.</td></tr>
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
<tr><td valign=\"top\">[Y25]</td>
    <td valign=\"top\">J. Yoo, M. Song, S. Qin, <em>Development of a conduction-based model for analyzing frozen startup of alkali-metal heat pipes</em>, Applied Thermal Engineering 278 (2025) 127475. <a href=\"https://doi.org/10.1016/j.applthermaleng.2025.127475\">doi:10.1016/j.applthermaleng.2025.127475</a></td></tr>
<tr><td valign=\"top\">[ATHOS]</td>
    <td valign=\"top\">L. Tutolo, R. Boccelli, S. Lorenzi, <em>A Multi-Fidelity Object-Oriented Modelica Library for Liquid-Metal Heat Pipes in Space Nuclear Systems</em>, Nuclear Engineering and Design, submitted (under review).</td></tr>
</table>
</html>"));
      end Ivanovskii_Conduction;

      model Ponnappan_Conduction
        "Ponnappan sodium heat pipe, case C1: frozen startup with the conduction-based heat pipe"
        extends Modelica.Icons.Example;
        import SI = Modelica.Units.SI;

        // --- Test conditions ([ATHOS], Sec. \"Sodium Heat Pipe Transient (Ponnappan)\"; [Y25]) ---
        parameter SI.Power Q_in = 289.6 "Total heat input, uniform on the evaporator outer surface";
        parameter Real emissivity = 0.6 "Emissivity of the condenser outer wall";
        parameter SI.Temperature T_amb(displayUnit="K") = 300 "Radiative sink";
        parameter SI.Temperature T_init(displayUnit="K") = 300 "Uniform initial (frozen) temperature";

        ATHOS.Components.Conduction.HeatPipeConduction2D HP(
          redeclare package Medium = ATHOS.Media.Sodium,
          Dwick_i=1.27e-2,
          Dwick_o=1.89e-2,
          Dclad_i=1.89e-2,
          Dclad_o=2.22e-2,
          Lev=37.5e-2,
          Lad=74.5e-2,
          Lcon=91e-2,
          n_ev=38,
          n_ad=74,
          n_con=91,
          nR_wick=5,
          nR_gap=0,
          nR_clad=5,
          kwick=14.9,
          rhowick=8000,
          cwick=490,
          kclad=14.9,
          rhoclad=8000,
          cclad=490,
          dT_melt=5,
          T_start=T_init,
          steadyState_init=false,
          wick(wickType=ATHOS.Wicks.WickType.Screen, porosity_screen=0.7525))
          "Conduction-based heat pipe"
          annotation (Placement(transformation(extent={{-32,-20},{32,20}})));
        Modelica.Thermal.HeatTransfer.Sources.FixedHeatFlow fixedHeatFlow[HP.n_ev](each Q_flow=Q_in/HP.n_ev)
          "Uniform heat input on the evaporator"
          annotation (Placement(transformation(extent={{-100,8},{-80,28}})));
        Modelica.Thermal.HeatTransfer.Components.BodyRadiation bodyRadiation[HP.n_con](Gr=emissivity*HP.A_lat_con)
          "Radiation of the condenser"
          annotation (Placement(transformation(extent={{50,-28},{70,-8}})));
        Modelica.Thermal.HeatTransfer.Sources.FixedTemperature fixedTemperature[HP.n_con](each T=T_amb) "Radiative sink"
          annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=180, origin={100,-18})));

        // --- Experimental data (Ponnappan 1989, digitized; x from the evaporator end cap) ---
          parameter Real T_exp_20min[19, 2] = [
            0.01722, 616.13;
            0.14022, 784.79;
            0.39114, 733.64;
            0.49692, 735.02;
            0.59533, 708.76;
            0.70111, 685.25;
            0.79705, 400.46;
            0.89545, 309.22;
            0.99877, 305.07;
            1.10209, 298.16;
            1.20787, 294.01;
            1.31119, 292.63;
            1.41205, 292.63;
            1.51538, 294.01;
            1.61624, 292.63;
            1.72202, 289.86;
            1.82288, 289.86;
            1.92866, 292.63;
            2.02952, 292.63]
            "Measured outer-wall temperature at 20 min: x [m], T [K]";
          parameter Real T_exp_30min[19, 2] = [
            0.01722, 681.11;
            0.14268, 798.62;
            0.39360, 755.76;
            0.49692, 761.29;
            0.60025, 751.61;
            0.70357, 754.38;
            0.80443, 739.17;
            0.90775, 735.02;
            1.00861, 705.99;
            1.11193, 632.72;
            1.21033, 325.81;
            1.31119, 292.63;
            1.41205, 292.63;
            1.51538, 294.01;
            1.61624, 292.63;
            1.72202, 289.86;
            1.82288, 289.86;
            1.92866, 292.63;
            2.02952, 292.63]
            "Measured outer-wall temperature at 30 min: x [m], T [K]";
          parameter Real T_exp_60min[19, 2] = [
            0.01968, 721.20;
            0.14268, 805.53;
            0.39360, 773.73;
            0.49692, 777.88;
            0.60025, 773.73;
            0.70357, 773.73;
            0.80443, 768.20;
            0.91021, 768.20;
            1.01353, 761.29;
            1.11439, 759.91;
            1.21771, 737.79;
            1.32103, 729.49;
            1.42435, 715.67;
            1.52768, 703.23;
            1.62362, 404.61;
            1.72202, 321.66;
            1.82534, 300.92;
            1.92866, 292.63;
            2.02952, 292.63]
            "Measured outer-wall temperature at 60 min: x [m], T [K]";

        // --- Post-processing ---
        SI.Length x[HP.n] = HP.x "Cell centres";
        SI.Temperature T_wall[HP.n] = HP.T_o "Outer wall surface temperature";
        SI.Temperature T_vap[HP.n] = HP.T "Vapour temperature";
        Real meltFront[HP.n] = HP.g_melt[1, :] "Liquid fraction at the wick inner radius";

      equation
        connect(fixedHeatFlow.port, HP.EvaporatorPort)
          annotation (Line(points={{-80,18},{-34.8,18},{-34.8,18.4}}, color={191,0,0}));
        connect(HP.CondenserPort, bodyRadiation.port_a)
          annotation (Line(points={{34.8,-18},{50,-18}}, color={191,0,0}));
        connect(bodyRadiation.port_b, fixedTemperature.port)
          annotation (Line(points={{70,-18},{90,-18}}, color={191,0,0}));
        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-120,-60},{120,60}})),
          experiment(StopTime=3600, Interval=5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p><b>Reference:</b> Ponnappan [Po], case C1, as modelled in [Y25].</p>
<p><b>Setup:</b> sodium heat pipe (evaporator 375 mm, adiabatic 745 mm, condenser 910 mm) starting from 300 K, 289.6 W on the evaporator, condenser radiating to 300 K.</p>
<p><b>Objective:</b> wall temperature profile at 20, 30 and 60 min against the measurements (<code>T_exp_20min</code>, ...).</p>
<p><b>Note:</b> the axial mesh does not resolve the moving vapour front: on the front the wall temperature depends on the mesh.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[Po]</td>
    <td valign=\"top\">R. Ponnappan, <em>Studies on the startup transients and performance of a gas loaded sodium heat pipe</em>, Universal Energy Systems Inc., Dayton, OH, 1989.</td></tr>
<tr><td valign=\"top\">[Y25]</td>
    <td valign=\"top\">J. Yoo, M. Song, S. Qin, <em>Development of a conduction-based model for analyzing frozen startup of alkali-metal heat pipes</em>, Applied Thermal Engineering 278 (2025) 127475. <a href=\"https://doi.org/10.1016/j.applthermaleng.2025.127475\">doi:10.1016/j.applthermaleng.2025.127475</a></td></tr>
<tr><td valign=\"top\">[ATHOS]</td>
    <td valign=\"top\">L. Tutolo, R. Boccelli, S. Lorenzi, <em>A Multi-Fidelity Object-Oriented Modelica Library for Liquid-Metal Heat Pipes in Space Nuclear Systems</em>, Nuclear Engineering and Design, submitted (under review).</td></tr>
</table>
</html>"));
      end Ponnappan_Conduction;

      model Jang_Conduction
        "Jang potassium heat pipe: frozen startup with the conduction-based heat pipe"
        extends Modelica.Icons.Example;
        import SI = Modelica.Units.SI;
        constant Real pi = Modelica.Constants.pi;

        // --- Test conditions ([ATHOS], Sec. \"Potassium Heat Pipe Frozen Startup (Jang)\") ---
        parameter SI.Power Q_heater = 500 "Electrical power of the silicon-carbide heater";
        parameter SI.Temperature T_shroud(displayUnit="K") = 300 "Cooling shroud temperature";
        parameter SI.Temperature T_init(displayUnit="K") = 300 "Uniform initial temperature";
        parameter Boolean steadyStateInit = false
          "false: frozen startup from T_init (validation); true: steady state at Q_heater, as used in [ATHOS] to
     calibrate R_ceramic against the 286 W removed by the cooling system"
          annotation (Evaluate=true);
        parameter SI.ThermalResistance R_ceramic = 13.6 "Calibrated resistance of each ceramic path heater -> shroud";
        // Radiation shield: 17 spiral layers of stainless steel sheet
        parameter Integer n_shields = 17 "Number of shield layers";
        parameter SI.Length th_shield = 0.0127e-2 "Thickness of each layer";
        parameter SI.Length gap_shield = 0.0432e-2 "Radial gap between layers";

        ATHOS.Components.Conduction.HeatPipeConduction2D HP(
          redeclare package Medium = ATHOS.Media.Potassium,
          Dwick_i=0.02007,
          Dwick_o=0.02210,
          Dclad_i=0.02210,
          Dclad_o=0.02540,
          Lev=0.139,
          Lad=0.4572 - (0.139 + 0.3048),
          Lcon=0.3048,
          n_ev=44,
          n_ad=4,
          n_con=96,
          nR_wick=3,
          nR_gap=0,
          nR_clad=3,
          kwick=8.119,
          rhowick=8000,
          cwick=490,
          kclad=8.119,
          rhoclad=8000,
          cclad=490,
          dT_melt=1,
          T_start=T_init,
          steadyState_init=steadyStateInit,
          wick(wickType=ATHOS.Wicks.WickType.Screen, porosity_screen=0.67))
          "Conduction-based heat pipe"
          annotation (Placement(transformation(extent={{-130,-10},{-70,30}})));

        // --- Heater: silicon carbide, 2D hollow cylinder with uniform generation ---
        Modelica.Blocks.Sources.Constant heaterPower(k=Q_heater) "Heater power"
          annotation (Placement(transformation(extent={{-70,40},{-50,60}})));
        ATHOS.Auxiliary.HollowCylinderHeater heater(
          T_start=T_init,
          SteadyState_init=steadyStateInit,
          L_tot=20.32e-2,
          nZ=64,
          nR=4,
          R_in=HP.Rclad_o + 2.5e-3,
          R_ext=2.7e-2,
          rho_nom=3100,
          c_nom=700,
          k_nom=120) "Radiant heater (its first cells face the evaporator)"
          annotation (Placement(transformation(extent={{-40,20},{-20,40}})));
        Modelica.Thermal.HeatTransfer.Components.BodyRadiation heaterToHP[HP.n_ev](Gr=0.56*HP.A_lat_ev)
          "Heater inner surface -> evaporator"
          annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=180, origin={-55,30})));
        Modelica.Thermal.HeatTransfer.Components.BodyRadiation heaterToShield[heater.nZ](
          each Gr=0.56*2*pi*heater.R_ext*heater.dz) "Heater outer surface -> first shield layer"
          annotation (Placement(transformation(extent={{-10,20},{10,40}})));

        // --- Radiation shield ---
        ATHOS.Auxiliary.HollowCylinder shields[n_shields](
          each T_start=T_init,
          each SteadyState_init=steadyStateInit,
          each L_tot=heater.L_tot,
          each nZ=heater.nZ,
          each nR=3,
          R_in={heater.R_ext + (i - 1)*(th_shield + gap_shield) for i in 1:
              n_shields},
          R_ext={heater.R_ext + (i - 1)*(th_shield + gap_shield) + th_shield for
              i in 1:n_shields},
          each rho_nom=8000,
          each k_nom=20,
          each c_nom=550) "Shield layers"
          annotation (Placement(transformation(extent={{20,20},{40,40}})));
        Modelica.Thermal.HeatTransfer.Components.BodyRadiation interShield[n_shields - 1, heater.nZ](
          Gr={{0.11*2*pi*(heater.R_ext + (i - 1)*(th_shield + gap_shield) + th_shield)*heater.dz for j in 1:heater.nZ}
              for i in 1:n_shields - 1}) "Radiation between consecutive layers"
          annotation (Placement(transformation(extent={{50,0},{70,20}})));
        Modelica.Thermal.HeatTransfer.Components.BodyRadiation lastShieldToShroud[heater.nZ](
          each Gr=0.2*2*pi*(heater.R_ext + (n_shields - 1)*(th_shield + gap_shield) + th_shield)*heater.dz)
          "Outermost layer -> shroud"
          annotation (Placement(transformation(extent={{80,20},{100,40}})));
        Modelica.Thermal.HeatTransfer.Sources.FixedTemperature shroudShield[heater.nZ](each T=T_shroud) "Shroud"
          annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=180, origin={120,30})));

        // --- Ceramic supports: lumped path heater -> shroud ---
        Modelica.Thermal.HeatTransfer.Components.ThermalResistor ceramic[heater.nR](each R=R_ceramic)
          "Ceramic supports at the heater end face"
          annotation (Placement(transformation(extent={{-20,52},{0,72}})));
        Modelica.Thermal.HeatTransfer.Sources.FixedTemperature shroudCeramic[heater.nR](each T=T_shroud) "Shroud"
          annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=180, origin={14,62})));

        // --- Condenser: radiation to the shroud ---
        Modelica.Thermal.HeatTransfer.Components.BodyRadiation condenserToShroud[HP.n_con](Gr=0.6*HP.A_lat_con)
          "Condenser -> shroud"
          annotation (Placement(transformation(extent={{-60,-30},{-40,-10}})));
        Modelica.Thermal.HeatTransfer.Sources.FixedTemperature shroudHP[HP.n_con](each T=T_shroud) "Shroud"
          annotation (Placement(transformation(extent={{-10,-10},{10,10}}, rotation=180, origin={-20,-20})));

        // --- Experimental data (Jang 1992, digitized; x from the evaporator end) ---
          parameter Real T_exp_6min[11, 2] = [
            0.00000, 329.22;
            0.02581, 343.19;
            0.07579, 343.19;
            0.12686, 325.41;
            0.17959, 300.00;
            0.23011, 298.73;
            0.28174, 298.73;
            0.33117, 300.00;
            0.38224, 300.00;
            0.43167, 302.54;
            0.45803, 302.54]
            "Measured outer-wall temperature at 6 min: x [m], T [K]";
          parameter Real T_exp_10min[11, 2] = [
            0.00000, 420.69;
            0.02526, 453.72;
            0.07579, 463.88;
            0.12741, 392.74;
            0.17959, 327.95;
            0.23011, 305.08;
            0.28174, 298.73;
            0.33117, 300.00;
            0.38224, 300.00;
            0.43167, 302.54;
            0.45803, 302.54]
            "Measured outer-wall temperature at 10 min: x [m], T [K]";
          parameter Real T_exp_14min[11, 2] = [
            0.00000, 579.49;
            0.02526, 585.84;
            0.07634, 574.41;
            0.12851, 517.24;
            0.17794, 390.20;
            0.22957, 336.84;
            0.28174, 298.73;
            0.33117, 300.00;
            0.38224, 300.00;
            0.43167, 302.54;
            0.45803, 302.54]
            "Measured outer-wall temperature at 14 min: x [m], T [K]";
          parameter Real T_exp_18min[11, 2] = [
            0.00000, 617.60;
            0.02581, 620.15;
            0.07634, 612.52;
            0.12851, 592.20;
            0.17959, 566.79;
            0.22957, 500.73;
            0.28064, 376.22;
            0.33172, 340.65;
            0.38224, 300.00;
            0.43167, 302.54;
            0.45803, 302.54]
            "Measured outer-wall temperature at 18 min: x [m], T [K]";

        // --- Post-processing ---
        SI.Length x[HP.n] = HP.x "Cell centres";
        SI.Temperature T_wall[HP.n] = HP.T_o "Outer wall surface temperature";
        SI.HeatFlowRate Q_removed = -HP.Q_flow_out "Heat removed through the condenser ([ATHOS]: about 286 W)";

      equation
        connect(heaterPower.y, heater.Q_in)
          annotation (Line(points={{-49,50},{-46,50},{-46,36},{-42,36}}, color={0,0,127}));
        connect(heater.portInner[1:HP.n_ev], heaterToHP.port_a)
          annotation (Line(points={{-40,30},{-45,30}}, color={191,0,0}));
        connect(heaterToHP.port_b, HP.EvaporatorPort)
          annotation (Line(points={{-65,30},{-68,30},{-68,40},{-132.625,40},{-132.625,28.4}}, color={191,0,0}));
        connect(heater.portOuter, heaterToShield.port_a)
          annotation (Line(points={{-20,30},{-10,30}}, color={191,0,0}));
        connect(heaterToShield.port_b, shields[1].portInner)
          annotation (Line(points={{10,30},{20,30}}, color={191,0,0}));
        connect(shields[1:n_shields - 1].portOuter, interShield.port_a)
          annotation (Line(points={{40,30},{44,30},{44,10},{50,10}}, color={191,0,0}));
        connect(interShield.port_b, shields[2:n_shields].portInner)
          annotation (Line(points={{70,10},{74,10},{74,46},{16,46},{16,30},{20,30}}, color={191,0,0}));
        connect(shields[n_shields].portOuter, lastShieldToShroud.port_a)
          annotation (Line(points={{40,30},{44,30},{44,50},{78,50},{78,30},{80,30}}, color={191,0,0}));
        connect(lastShieldToShroud.port_b, shroudShield.port)
          annotation (Line(points={{100,30},{110,30}}, color={191,0,0}));
        connect(heater.portUpper, ceramic.port_a)
          annotation (Line(points={{-30,40},{-30,62},{-20,62}}, color={191,0,0}));
        connect(ceramic.port_b, shroudCeramic.port)
          annotation (Line(points={{0,62},{4,62}}, color={191,0,0}));
        connect(HP.CondenserPort, condenserToShroud.port_a)
          annotation (Line(points={{-67.375,-8},{-64,-8},{-64,-20},{-60,-20}}, color={191,0,0}));
        connect(condenserToShroud.port_b, shroudHP.port)
          annotation (Line(points={{-40,-20},{-30,-20}}, color={191,0,0}));
        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-140,-40},{140,80}})),
          experiment(StopTime=1080, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p><b>Reference:</b> Jang [J].</p>
<p><b>Setup:</b> stainless-steel potassium heat pipe (evaporator 139 mm, adiabatic 13.4 mm, condenser 304.8 mm) starting from 300 K, heated by a radiant silicon-carbide heater (500 W) surrounded by radiation shields; condenser radiating to a 300 K shroud.</p>
<p><b>Objective:</b> wall temperature profile at 6, 10, 14 and 18 min against the measurements (<code>T_exp_6min</code>, ...).</p>
<p><b>Note:</b> the heater supports are a calibrated resistance <code>R_ceramic</code>; <code>steadyStateInit</code> = true repeats the calibration.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[J]</td>
    <td valign=\"top\">J.H. Jang, <em>A Study of Start-Up Characteristics of a Potassium Heat Pipe from the Frozen State</em>, NASA, 1992.</td></tr>
<tr><td valign=\"top\">[ATHOS]</td>
    <td valign=\"top\">L. Tutolo, R. Boccelli, S. Lorenzi, <em>A Multi-Fidelity Object-Oriented Modelica Library for Liquid-Metal Heat Pipes in Space Nuclear Systems</em>, Nuclear Engineering and Design, submitted (under review).</td></tr>
</table>
</html>"));
      end Jang_Conduction;

      annotation (Documentation(info="<html>
<p>Validation tests of <a href=\"modelica://ATHOS.Components.Conduction.HeatPipeConduction2D\">HeatPipeConduction2D</a>. The benches shared with the other
components are the partial models of <a href=\"modelica://ATHOS.ValidationTests.BaseClasses\">ValidationTests.BaseClasses</a>.</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Test</th><th>Description</th></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.Conduction.Ivanovskii_Conduction\">Ivanovskii_Conduction</a></td><td>Ivanovskii heat pipe, 615 W: conduction-based heat pipe</td></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.Conduction.Ponnappan_Conduction\">Ponnappan_Conduction</a></td><td>Ponnappan sodium heat pipe, case C1: frozen startup with the conduction-based heat pipe</td></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.Conduction.Jang_Conduction\">Jang_Conduction</a></td><td>Jang potassium heat pipe: frozen startup with the conduction-based heat pipe</td></tr>
</table>
</html>"));
    end Conduction;

    package VaporSaturated2Eqs "Tests of Components.VaporSaturated2Eqs.HeatPipe2Eqs"
      extends Modelica.Icons.ExamplesPackage;

      model Ivanovskii_2Eqs
        "Ivanovskii heat pipe, 615 W: 2-equation heat pipe"
        extends Modelica.Icons.Example;
        extends ATHOS.ValidationTests.BaseClasses.PartialIvanovskii              (redeclare
            ATHOS.Components.VaporSaturated2Eqs.HeatPipe2Eqs HP);
        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-120,-60},{120,60}})),
          experiment(StopTime=3000, Interval=5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p>BaseClasses.PartialIvanovskii with HP = VaporSaturated2Eqs.HeatPipe2Eqs. Reference, setup and objective: see the base class.</p>
</html>"));
      end Ivanovskii_2Eqs;

      model Ivanovskii_2Eqs_FluxComparison
        "Ivanovskii heat pipe, 615 W: 2-equation heat pipe, HLL (default) vs LLF flux"
        extends Modelica.Icons.Example;
        import SI = Modelica.Units.SI;
        ATHOS.ValidationTests.VaporSaturated2Eqs.Ivanovskii_2Eqs HLL "Default numerical flux (HLL_Flux)"
          annotation (Placement(transformation(extent={{-60,-20},{-20,20}})));
        ATHOS.ValidationTests.VaporSaturated2Eqs.Ivanovskii_2Eqs LLF(HP(redeclare function numFlux = ATHOS.Components.Numerics.Saturated2Eqs.LLF_Flux))
          "Same bench with Saturated2Eqs.LLF_Flux"
          annotation (Placement(transformation(extent={{20,-20},{60,20}})));
        SI.TemperatureDifference dT_vap[HLL.HP.n] = LLF.T_vap - HLL.T_vap "Vapour temperature, LLF - HLL";
        SI.TemperatureDifference dT_vap_max = max(abs(dT_vap)) "Largest |dT_vap| along the pipe";
        SI.PressureDifference dp_vap[HLL.HP.n] = LLF.HP.p - HLL.HP.p "Vapour pressure, LLF - HLL";
        SI.PressureDifference dp_axial_HLL = HLL.HP.p[1] - HLL.HP.p[HLL.HP.n] "Vapour pressure drop, first - last cell (HLL)";
        SI.PressureDifference dp_axial_LLF = LLF.HP.p[1] - LLF.HP.p[LLF.HP.n] "Vapour pressure drop, first - last cell (LLF)";
        SI.TemperatureDifference rms_HLL = sqrt(sum(HLL.dT_err.^2)/size(HLL.dT_err, 1))
          "RMS deviation from the measurements (HLL)";
        SI.TemperatureDifference rms_LLF = sqrt(sum(LLF.dT_err.^2)/size(LLF.dT_err, 1))
          "RMS deviation from the measurements (LLF)";
        annotation (
          experiment(StopTime=3000, Interval=5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p><b>Objective:</b> compare the default flux (<code>HLL</code>) with <code>LLF</code> on the Ivanovskii bench (Ivanovskii_2Eqs); mesh, reconstruction and initialization are the same, and both run in one simulation.</p>
<p><b>Outputs:</b> differences LLF - HLL <code>dT_vap</code>, <code>dp_vap</code>, <code>dT_vap_max</code>; axial pressure drops <code>dp_axial_HLL</code>, <code>dp_axial_LLF</code>; RMS deviations from the measurements <code>rms_HLL</code>, <code>rms_LLF</code>.</p>
</html>"));
      end Ivanovskii_2Eqs_FluxComparison;

      model SAFE30_2Eqs
        "SAFE-30 power ramp-down: 2-equation heat pipe"
        extends Modelica.Icons.Example;
        extends ATHOS.ValidationTests.BaseClasses.PartialSAFE30              (redeclare
            ATHOS.Components.VaporSaturated2Eqs.HeatPipe2Eqs HP);
        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-160,-60},{120,80}})),
          experiment(StartTime=11432, StopTime=14000, Interval=4, Tolerance=1e-04, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p>BaseClasses.PartialSAFE30 with HP = VaporSaturated2Eqs.HeatPipe2Eqs. Reference, setup and objective: see the base class.</p>
</html>"));
      end SAFE30_2Eqs;

      model SAFE30_Startup_2Eqs
        "SAFE-30 frozen startup and shutdown: 2-equation heat pipe (startup = true)"
        extends Modelica.Icons.Example;
        extends ATHOS.ValidationTests.BaseClasses.PartialSAFE30Startup              (redeclare
            ATHOS.Components.VaporSaturated2Eqs.HeatPipe2Eqs HP(startup=true));
        Modelica.Units.SI.Length L_continuum = HP.continuumFraction*HP.Lhp "Length of vapour core in the continuum regime";
        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-160,-60},{120,80}})),
          experiment(StopTime=19200, Interval=10, Tolerance=1e-04, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p>BaseClasses.PartialSAFE30Startup with HP = VaporSaturated2Eqs.HeatPipe2Eqs (<code>startup = true</code>). Reference, setup and objective: see the base class.</p>
</html>"));
      end SAFE30_Startup_2Eqs;

      model SAFE30_Startup_Pool_2Eqs
        "SAFE-30 frozen startup and shutdown with the condenser pool: 2-equation heat pipe (startup = true)"
        extends SAFE30_Startup_2Eqs(pool=true);
        annotation (
          experiment(StopTime=19200, Interval=10, Tolerance=1e-04, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p>SAFE30_Startup_2Eqs with <code>pool = true</code>: the sodium in excess of the wick inventory forms a pool at the condenser end ([H] Sec. 2.7) and closes the vapour core at its surface.</p>
<p><b>Objective:</b> effect of the pool: same 550 K crossing times, shorter active condenser, so a higher plateau at TC1-TC4 and a lower temperature at TC5, just beyond the pool surface.</p>
<p><b>Possible extensions:</b> axial conduction and heat capacity of the pool liquid, not modelled.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
</table>
</html>"));
      end SAFE30_Startup_Pool_2Eqs;

      model INL_2Eqs
        "INL SPR potassium heat pipe: 2-equation heat pipe"
        extends Modelica.Icons.Example;
        extends ATHOS.ValidationTests.BaseClasses.PartialINLPotassium              (redeclare
            ATHOS.Components.VaporSaturated2Eqs.HeatPipe2Eqs HP);
        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-80,-60},{80,40}})),
          experiment(StopTime=100, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p>BaseClasses.PartialINLPotassium with HP = VaporSaturated2Eqs.HeatPipe2Eqs. Reference, setup and objective: see the base class.</p>
</html>"));
      end INL_2Eqs;

      model INL_2Eqs_FluxComparison
        "INL SPR potassium heat pipe: 2-equation heat pipe, HLL (default) vs LLF flux"
        extends Modelica.Icons.Example;
        import SI = Modelica.Units.SI;
        ATHOS.ValidationTests.VaporSaturated2Eqs.INL_2Eqs HLL "Default numerical flux (HLL_Flux)"
          annotation (Placement(transformation(extent={{-60,-20},{-20,20}})));
        ATHOS.ValidationTests.VaporSaturated2Eqs.INL_2Eqs LLF(HP(redeclare function numFlux = ATHOS.Components.Numerics.Saturated2Eqs.LLF_Flux))
          "Same bench with Saturated2Eqs.LLF_Flux"
          annotation (Placement(transformation(extent={{20,-20},{60,20}})));
        SI.TemperatureDifference dT_vap[HLL.HP.n] = LLF.HP.T - HLL.HP.T "Vapour temperature, LLF - HLL";
        SI.TemperatureDifference dT_vap_max = max(abs(dT_vap)) "Largest |dT_vap| along the pipe";
        SI.TemperatureDifference dT_o[HLL.HP.n] = LLF.HP.T_o - HLL.HP.T_o "Outer surface temperature, LLF - HLL";
        SI.TemperatureDifference dT_o_max = max(abs(dT_o)) "Largest |dT_o| along the pipe";
        SI.PressureDifference dp_axial_HLL = HLL.HP.p[1] - HLL.HP.p[HLL.HP.n] "Vapour pressure drop, first - last cell (HLL)";
        SI.PressureDifference dp_axial_LLF = LLF.HP.p[1] - LLF.HP.p[LLF.HP.n] "Vapour pressure drop, first - last cell (LLF)";
        annotation (
          experiment(StopTime=100, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p><b>Objective:</b> compare the default flux (<code>HLL</code>) with <code>LLF</code> on the INL bench (INL_2Eqs); mesh, reconstruction and initialization are the same, and both run in one simulation.</p>
<p><b>Outputs:</b> differences LLF - HLL of vapour and outer-wall temperature <code>dT_vap</code>, <code>dT_o</code>, <code>dT_vap_max</code>, <code>dT_o_max</code>; axial pressure drops <code>dp_axial_HLL</code>, <code>dp_axial_LLF</code>.</p>
</html>"));
      end INL_2Eqs_FluxComparison;

      annotation (Documentation(info="<html>
<p>Validation tests of <a href=\"modelica://ATHOS.Components.VaporSaturated2Eqs.HeatPipe2Eqs\">HeatPipe2Eqs</a>. The benches shared with the other
components are the partial models of <a href=\"modelica://ATHOS.ValidationTests.BaseClasses\">ValidationTests.BaseClasses</a>.</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Test</th><th>Description</th></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.VaporSaturated2Eqs.Ivanovskii_2Eqs\">Ivanovskii_2Eqs</a></td><td>Ivanovskii heat pipe, 615 W: 2-equation heat pipe</td></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.VaporSaturated2Eqs.Ivanovskii_2Eqs_FluxComparison\">Ivanovskii_2Eqs_FluxComparison</a></td><td>Ivanovskii heat pipe, 615 W: 2-equation heat pipe, HLL (default) vs LLF flux</td></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.VaporSaturated2Eqs.SAFE30_2Eqs\">SAFE30_2Eqs</a></td><td>SAFE-30 power ramp-down: 2-equation heat pipe</td></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.VaporSaturated2Eqs.SAFE30_Startup_2Eqs\">SAFE30_Startup_2Eqs</a></td><td>SAFE-30 frozen startup and shutdown: 2-equation heat pipe (startup = true)</td></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.VaporSaturated2Eqs.SAFE30_Startup_Pool_2Eqs\">SAFE30_Startup_Pool_2Eqs</a></td><td>SAFE-30 frozen startup and shutdown with the condenser pool: 2-equation heat pipe</td></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.VaporSaturated2Eqs.INL_2Eqs\">INL_2Eqs</a></td><td>INL SPR potassium heat pipe: 2-equation heat pipe</td></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.VaporSaturated2Eqs.INL_2Eqs_FluxComparison\">INL_2Eqs_FluxComparison</a></td><td>INL SPR potassium heat pipe: 2-equation heat pipe, HLL (default) vs LLF flux</td></tr>
</table>
</html>"));
    end VaporSaturated2Eqs;

    package HighFidelity3Eqs "Tests of Components.HighFidelity3Eqs.HeatPipe3Eqs"
      extends Modelica.Icons.ExamplesPackage;

      model Ivanovskii_3Eqs
        "Ivanovskii heat pipe, 615 W: 3-equation heat pipe"
        extends Modelica.Icons.Example;
        extends ATHOS.ValidationTests.BaseClasses.PartialIvanovskii              (redeclare
            ATHOS.Components.HighFidelity3Eqs.HeatPipe3Eqs HP);
        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-120,-60},{120,60}})),
          experiment(StopTime=3000, Interval=5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p>BaseClasses.PartialIvanovskii with HP = HighFidelity3Eqs.HeatPipe3Eqs. Reference, setup and objective: see the base class.</p>
</html>"));
      end Ivanovskii_3Eqs;

      model Ivanovskii_3Eqs_FluxComparison
        "Ivanovskii heat pipe, 615 W: 3-equation heat pipe, HLLC (default) vs LLF flux"
        extends Modelica.Icons.Example;
        import SI = Modelica.Units.SI;
        ATHOS.ValidationTests.HighFidelity3Eqs.Ivanovskii_3Eqs HLLC "Default numerical flux (HLLC_Flux)"
          annotation (Placement(transformation(extent={{-60,-20},{-20,20}})));
        ATHOS.ValidationTests.HighFidelity3Eqs.Ivanovskii_3Eqs LLF(HP(redeclare function numFlux = ATHOS.Components.Numerics.Euler3Eqs.LLF_Flux))
          "Same bench with Euler3Eqs.LLF_Flux"
          annotation (Placement(transformation(extent={{20,-20},{60,20}})));
        SI.TemperatureDifference dT_vap[HLLC.HP.n] = LLF.T_vap - HLLC.T_vap "Vapour temperature, LLF - HLLC";
        SI.TemperatureDifference dT_vap_max = max(abs(dT_vap)) "Largest |dT_vap| along the pipe";
        SI.PressureDifference dp_vap[HLLC.HP.n] = LLF.HP.p - HLLC.HP.p "Vapour pressure, LLF - HLLC";
        SI.PressureDifference dp_axial_HLLC = HLLC.HP.p[1] - HLLC.HP.p[HLLC.HP.n] "Vapour pressure drop, first - last cell (HLLC)";
        SI.PressureDifference dp_axial_LLF = LLF.HP.p[1] - LLF.HP.p[LLF.HP.n] "Vapour pressure drop, first - last cell (LLF)";
        SI.TemperatureDifference rms_HLLC = sqrt(sum(HLLC.dT_err.^2)/size(HLLC.dT_err, 1))
          "RMS deviation from the measurements (HLLC)";
        SI.TemperatureDifference rms_LLF = sqrt(sum(LLF.dT_err.^2)/size(LLF.dT_err, 1))
          "RMS deviation from the measurements (LLF)";
        annotation (
          experiment(StopTime=3000, Interval=5, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p><b>Objective:</b> compare the default flux (<code>HLLC</code>) with <code>LLF</code> on the Ivanovskii bench (Ivanovskii_3Eqs); mesh, reconstruction and initialization are the same, and both run in one simulation.</p>
<p><b>Outputs:</b> differences LLF - HLLC <code>dT_vap</code>, <code>dp_vap</code>, <code>dT_vap_max</code>; axial pressure drops <code>dp_axial_HLLC</code>, <code>dp_axial_LLF</code>; RMS deviations from the measurements <code>rms_HLLC</code>, <code>rms_LLF</code>.</p>
</html>"));
      end Ivanovskii_3Eqs_FluxComparison;

      model SAFE30_3Eqs
        "SAFE-30 power ramp-down: 3-equation heat pipe"
        extends Modelica.Icons.Example;
        extends ATHOS.ValidationTests.BaseClasses.PartialSAFE30              (redeclare
            ATHOS.Components.HighFidelity3Eqs.HeatPipe3Eqs HP);
        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-160,-60},{120,80}})),
          experiment(StartTime=11432, StopTime=14000, Interval=4, Tolerance=1e-04, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p>BaseClasses.PartialSAFE30 with HP = HighFidelity3Eqs.HeatPipe3Eqs. Reference, setup and objective: see the base class.</p>
</html>"));
      end SAFE30_3Eqs;

      model SAFE30_Startup_3Eqs
        "SAFE-30 frozen startup and shutdown: 3-equation heat pipe (startup = true)"
        extends Modelica.Icons.Example;
        extends ATHOS.ValidationTests.BaseClasses.PartialSAFE30Startup              (redeclare
            ATHOS.Components.HighFidelity3Eqs.HeatPipe3Eqs HP(startup=true));
        Modelica.Units.SI.Length L_continuum = HP.continuumFraction*HP.Lhp "Length of vapour core in the continuum regime";
        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-160,-60},{120,80}})),
          experiment(StopTime=19200, Interval=10, Tolerance=5e-05, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p>BaseClasses.PartialSAFE30Startup with HP = HighFidelity3Eqs.HeatPipe3Eqs (<code>startup = true</code>). Reference, setup and objective: see the base class.</p>
<p><b>Note:</b> tolerance 5e-5 (1e-4 in the 2-equation tests). With 1e-4 Dassl can enter, on the plateau, a phase of very small
steps that follows a small oscillation of the momentum in the condenser, sustained by the integrator and absent with 2e-4
or 5e-5; the solution is the same (550 K crossing times within about 1 s), but the run is several times slower.</p>
</html>"));
      end SAFE30_Startup_3Eqs;

      model SAFE30_Startup_Pool_3Eqs
        "SAFE-30 frozen startup and shutdown with the condenser pool: 3-equation heat pipe (startup = true)"
        extends SAFE30_Startup_3Eqs(pool=true);
        annotation (
          experiment(StopTime=19200, Interval=10, Tolerance=5e-05, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p>SAFE30_Startup_3Eqs with <code>pool = true</code>: the sodium in excess of the wick inventory forms a pool at the condenser end ([H] Sec. 2.7) and closes the vapour core at its surface.</p>
<p><b>Objective:</b> effect of the pool: same 550 K crossing times, shorter active condenser, so a higher plateau at TC1-TC4 and a lower temperature at TC5, just beyond the pool surface.</p>
<p><b>Possible extensions:</b> axial conduction and heat capacity of the pool liquid, not modelled.</p>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
</table>
</html>"));
      end SAFE30_Startup_Pool_3Eqs;

      model INL_3Eqs
        "INL SPR potassium heat pipe: 3-equation heat pipe"
        extends Modelica.Icons.Example;
        extends ATHOS.ValidationTests.BaseClasses.PartialINLPotassium              (redeclare
            ATHOS.Components.HighFidelity3Eqs.HeatPipe3Eqs HP);
        annotation (
          Diagram(coordinateSystem(preserveAspectRatio=false, extent={{-80,-60},{80,40}})),
          experiment(StopTime=100, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p>BaseClasses.PartialINLPotassium with HP = HighFidelity3Eqs.HeatPipe3Eqs. Reference, setup and objective: see the base class.</p>
</html>"));
      end INL_3Eqs;

      model INL_3Eqs_FluxComparison
        "INL SPR potassium heat pipe: 3-equation heat pipe, HLLC (default) vs LLF flux"
        extends Modelica.Icons.Example;
        import SI = Modelica.Units.SI;
        ATHOS.ValidationTests.HighFidelity3Eqs.INL_3Eqs HLLC "Default numerical flux (HLLC_Flux)"
          annotation (Placement(transformation(extent={{-60,-20},{-20,20}})));
        ATHOS.ValidationTests.HighFidelity3Eqs.INL_3Eqs LLF(HP(redeclare function numFlux = ATHOS.Components.Numerics.Euler3Eqs.LLF_Flux))
          "Same bench with Euler3Eqs.LLF_Flux"
          annotation (Placement(transformation(extent={{20,-20},{60,20}})));
        SI.TemperatureDifference dT_vap[HLLC.HP.n] = LLF.HP.T - HLLC.HP.T "Vapour temperature, LLF - HLLC";
        SI.TemperatureDifference dT_vap_max = max(abs(dT_vap)) "Largest |dT_vap| along the pipe";
        SI.TemperatureDifference dT_o[HLLC.HP.n] = LLF.HP.T_o - HLLC.HP.T_o "Outer surface temperature, LLF - HLLC";
        SI.TemperatureDifference dT_o_max = max(abs(dT_o)) "Largest |dT_o| along the pipe";
        SI.PressureDifference dp_axial_HLLC = HLLC.HP.p[1] - HLLC.HP.p[HLLC.HP.n] "Vapour pressure drop, first - last cell (HLLC)";
        SI.PressureDifference dp_axial_LLF = LLF.HP.p[1] - LLF.HP.p[LLF.HP.n] "Vapour pressure drop, first - last cell (LLF)";
        annotation (
          experiment(StopTime=100, Interval=1, Tolerance=1e-06, __Dymola_Algorithm="Dassl"),
          Documentation(info="<html>
<p><b>Objective:</b> compare the default flux (<code>HLLC</code>) with <code>LLF</code> on the INL bench (INL_3Eqs); mesh, reconstruction and initialization are the same, and both run in one simulation.</p>
<p><b>Outputs:</b> differences LLF - HLLC of vapour and outer-wall temperature <code>dT_vap</code>, <code>dT_o</code>, <code>dT_vap_max</code>, <code>dT_o_max</code>; axial pressure drops <code>dp_axial_HLLC</code>, <code>dp_axial_LLF</code>.</p>
</html>"));
      end INL_3Eqs_FluxComparison;

      annotation (Documentation(info="<html>
<p>Validation tests of <a href=\"modelica://ATHOS.Components.HighFidelity3Eqs.HeatPipe3Eqs\">HeatPipe3Eqs</a>. The benches shared with the other
components are the partial models of <a href=\"modelica://ATHOS.ValidationTests.BaseClasses\">ValidationTests.BaseClasses</a>.</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Test</th><th>Description</th></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.HighFidelity3Eqs.Ivanovskii_3Eqs\">Ivanovskii_3Eqs</a></td><td>Ivanovskii heat pipe, 615 W: 3-equation heat pipe</td></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.HighFidelity3Eqs.Ivanovskii_3Eqs_FluxComparison\">Ivanovskii_3Eqs_FluxComparison</a></td><td>Ivanovskii heat pipe, 615 W: 3-equation heat pipe, HLLC (default) vs LLF flux</td></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.HighFidelity3Eqs.SAFE30_3Eqs\">SAFE30_3Eqs</a></td><td>SAFE-30 power ramp-down: 3-equation heat pipe</td></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.HighFidelity3Eqs.SAFE30_Startup_3Eqs\">SAFE30_Startup_3Eqs</a></td><td>SAFE-30 frozen startup and shutdown: 3-equation heat pipe (startup = true)</td></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.HighFidelity3Eqs.SAFE30_Startup_Pool_3Eqs\">SAFE30_Startup_Pool_3Eqs</a></td><td>SAFE-30 frozen startup and shutdown with the condenser pool: 3-equation heat pipe</td></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.HighFidelity3Eqs.INL_3Eqs\">INL_3Eqs</a></td><td>INL SPR potassium heat pipe: 3-equation heat pipe</td></tr>
<tr><td><a href=\"modelica://ATHOS.ValidationTests.HighFidelity3Eqs.INL_3Eqs_FluxComparison\">INL_3Eqs_FluxComparison</a></td><td>INL SPR potassium heat pipe: 3-equation heat pipe, HLLC (default) vs LLF flux</td></tr>
</table>
</html>"));
    end HighFidelity3Eqs;

    annotation (Documentation(info="<html>
<p>Benches that compare the heat pipes of the library with experiments and reference calculations. The tests are
grouped by component, in the order of <a href=\"modelica://ATHOS.Components\">Components</a>:</p>
<ul>
<li><a href=\"modelica://ATHOS.ValidationTests.ResistanceNetwork\">ResistanceNetwork</a>: HeatPipeResistanceNetwork;</li>
<li><a href=\"modelica://ATHOS.ValidationTests.Conduction\">Conduction</a>: HeatPipeConduction2D;</li>
<li><a href=\"modelica://ATHOS.ValidationTests.VaporSaturated2Eqs\">VaporSaturated2Eqs</a>: HeatPipe2Eqs;</li>
<li><a href=\"modelica://ATHOS.ValidationTests.HighFidelity3Eqs\">HighFidelity3Eqs</a>: HeatPipe3Eqs.</li>
</ul>
<p>Every bench with two or more fidelity levels is a partial model in
<a href=\"modelica://ATHOS.ValidationTests.BaseClasses\">BaseClasses</a> with a replaceable heat pipe; the concrete
tests only redeclare it.</p>
<table border=\"1\" cellspacing=\"0\" cellpadding=\"2\">
<tr><th>Case</th><th>Fluid</th><th>Transient</th><th>Tests</th><th>Reference</th></tr>
<tr><td>Ivanovskii, 615 W</td><td>Na</td><td>steady state</td>
    <td>Ivanovskii_2Eqs, Ivanovskii_3Eqs, Ivanovskii_ResistanceNetwork, Ivanovskii_Conduction</td><td>[Iv], [H] Sec. 3.3</td></tr>
<tr><td>SAFE-30 module, power ramp-down</td><td>Na</td><td>11432-14000 s from the plateau</td>
    <td>SAFE30_2Eqs, SAFE30_3Eqs</td><td>[VD], [H] Sec. 3.4</td></tr>
<tr><td>SAFE-30 module, frozen startup and shutdown</td><td>Na</td><td>0-19200 s from 296 K</td>
    <td>SAFE30_Startup_2Eqs, SAFE30_Startup_3Eqs</td><td>[VD], [H] Sec. 3.4</td></tr>
<tr><td>SAFE-30 module, frozen startup and shutdown with the condenser pool</td><td>Na</td><td>0-19200 s from 296 K</td>
    <td>SAFE30_Startup_Pool_2Eqs, SAFE30_Startup_Pool_3Eqs</td><td>[VD], [H] Secs. 2.7, 3.4</td></tr>
<tr><td>INL Special Purpose Reactor heat pipe, 4500 W</td><td>K</td><td>steady state, air cooling</td>
    <td>INL_2Eqs, INL_3Eqs, INL_ResistanceNetwork</td><td>[St]</td></tr>
<tr><td>Ponnappan, case C1</td><td>Na</td><td>frozen startup</td><td>Ponnappan_Conduction</td><td>[Po], [Y25]</td></tr>
<tr><td>Jang</td><td>K</td><td>frozen startup, radiant heater</td><td>Jang_Conduction</td><td>[J]</td></tr>
</table>
<h4>References</h4>
<table border=\"0\" cellspacing=\"0\" cellpadding=\"2\">
<tr><td valign=\"top\">[H]</td>
    <td valign=\"top\">J.E. Hansel, C. da Silva Bourdot Dutra, L. Charlot, E. Merzari, <em>The liquid-conduction, vapor-flow heat pipe model in Sockeye</em>, Nuclear Engineering and Design 426 (2024) 113359. <a href=\"https://doi.org/10.1016/j.nucengdes.2024.113359\">doi:10.1016/j.nucengdes.2024.113359</a></td></tr>
<tr><td valign=\"top\">[Iv]</td>
    <td valign=\"top\">M.N. Ivanovskii, V.P. Sorokin, I.V. Yagodkin, <em>The Physical Principles of Heat Pipes</em>, Clarendon Press, Oxford, 1982.</td></tr>
<tr><td valign=\"top\">[VD]</td>
    <td valign=\"top\">M.K. Van Dyke, J.J. Martin, M.G. Houts, <em>Overview of Non-nuclear Testing of the Safe, Affordable 30-kW Fission Engine, Including End-to-End Demonstrator Testing</em>, NASA/TM-2003-212930, 2003.</td></tr>
<tr><td valign=\"top\">[St]</td>
    <td valign=\"top\">J.W. Sterbentz, J.E. Werner, A.J. Hummel, J.C. Kennedy, R.C. O'Brien, A.M. Dion, R.N. Wright, K.P. Ananth, <em>Preliminary Assessment of Two Alternative Core Design Concepts for the Special Purpose Reactor</em>, Idaho National Laboratory, 2017. <a href=\"https://doi.org/10.2172/1413987\">doi:10.2172/1413987</a></td></tr>
<tr><td valign=\"top\">[Po]</td>
    <td valign=\"top\">R. Ponnappan, <em>Studies on the startup transients and performance of a gas loaded sodium heat pipe</em>, Universal Energy Systems Inc., Dayton, OH, 1989.</td></tr>
<tr><td valign=\"top\">[J]</td>
    <td valign=\"top\">J.H. Jang, <em>A Study of Start-Up Characteristics of a Potassium Heat Pipe from the Frozen State</em>, NASA, 1992.</td></tr>
<tr><td valign=\"top\">[Y25]</td>
    <td valign=\"top\">J. Yoo, M. Song, S. Qin, <em>Development of a conduction-based model for analyzing frozen startup of alkali-metal heat pipes</em>, Applied Thermal Engineering 278 (2025) 127475. <a href=\"https://doi.org/10.1016/j.applthermaleng.2025.127475\">doi:10.1016/j.applthermaleng.2025.127475</a></td></tr>
</table>
</html>"));
  end ValidationTests;

  annotation (
    Icon(
      coordinateSystem(preserveAspectRatio=true, extent={{-100,-100},{100,100}}),
        graphics={Polygon(
          points={{-100,-100},{100,-100},{100,100},{-100,100},{-100,-100}},
          lineColor={28,108,200},
          lineThickness=1,
          fillColor={255,255,255},
          fillPattern=FillPattern.Solid), Bitmap(
          extent={{-102,-98},{102,98}},
          fileName="",
          imageSource=
              "iVBORw0KGgoAAAANSUhEUgAAAf8AAAIFCAYAAADcEPRcAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAAEnQAABJ0Ad5mH3gAAA05SURBVHhe7d07lhxJAUDRbjaBM2xhMGXBigaLdWDJYj04wzpk4bCFwtDo0KppSd2VFVkR8e71lEZVRFRmvvz0OXq+XC6XJwAg4w/XGwCAvYk/AMSIPwDEiD8AxIg/AMSIPwDEiD8AxIg/AMSIPwDEiD8AxIg/AMSIPwDEiD8AxIg/AMSIPwDEiD8AxIg/AMSIPwDEiD8AxIg/AMSIPwDEiD8AxIg/AMSIPwDEiD8AxIg/AMSIPwDEiD8AxIg/AMSIPwDEiD8AxIg/AMSIPwDEiD8AxIg/AMSIPwDEiD8AxIg/AMQ8Xy6Xy/VGPvvT3/59velmnz5+uN40pXvOeWe3/p6j1vfW8Ry123xeGjW3I2ZYl1vMuJajzf5bufMHuDJrrGYd1/esOOYC8f8GOyw0zX7szz6+l1Yaa434A/xmlVitMM4Vxlgm/idxIMDcVjtGZx7vzGPjM/EH8laN1YzjnnFM/J74AyxsptjONBa+T/xfYQeGjh2O9xnmMMMYeDvxB7J2CtYj5/LI7+Y24g8k7RisR8zpEd/JceJ/IgcJzGHnY/HMuZ35XdyX+AMphWCdMcczvoNxxP+KHRr2VTq+R8515GdzDvEHEgTrPqzjHsQf2F41WNV582PifzIHI5yrfszV58/rxB/YlvB9Zh24Jv7AlgTva9aDl8T/BQcH7MGx/DrrwhfiD2xF4L7P+vAk/o/h4APgkcQfAGKeL5fL5Xpj1Zl35J8+frjeNIUz12Blt/5+o9b31vEcNeN8Ro3pNUfGeW2VcZ85zpUdWeMziP9vzt6hZ98xRhq51rOv66i5P2reM85n1Jhec2Scrzlr7EfGPWqMR8bE+3nsD3CDEbEa8ZnwGvEHeKeRkR752fCF+D/IqEdnwFhnxPmM76BN/AHe6Mwon/ld9Ii/u3DgDcSYnYg/wA88KvyP+l72J/4AECP+D+R1AwCPIP4AECP+ABCTj79H7wDU5OMPADXi/2CePABwNvEHgBjxB4CYdPw9cgegKB1/ACgSfwCIEf8JeP0AwJnEHwBisvF3tw1AVTb+AFAl/gAQI/6T8BoCgLOIPwDEiD8AxCTj7xE7AGXJ+ANAmfhPxBMJAM4g/gAQI/4Hffr44XoTAEwtF3+P1gGoy8X/ntz1A7Ai8QeAGPGfjNcSAIwm/nfg8T8AK3m+XC6X6427uvdd9cvo3/Ozd7+YuOdaXZt97UbOfSdHfscRa3xkPEfNNp8R43k6OCbez50/AMSI/41cpQKwKo/9b3Qd/3t+9tMrn7+Te6/VS7Ov28i57+TI7zhijY+M56jZ5jNiPLM7sl6zcucPAN+x4wWP+N/JjleGAHy22wVAJv67/XAAnGunjmTiDwBH7XIBIP43OOMR/y47GMBudjg/iz8AvNPqFwDiDwA3WPkCIBH/s36gM14HADyS89zXzurLvSXiD8D9uAD42ooXAOIPwLu5APjaahcA4v9OZ+7wq+1MQMuZ58MVrHTOFn8AbuYC4GurXABsH/9VfgiAVbkA+NoK3dk+/mdzEABFzn1rEX8A7sIFwDrEf3IrPD4C+MIFwBrE/x3s1AA/5lw5P/EH4O5cAMxt6/h7ZA7wOC4A5vV8uVwu1xt3ce/4v2dHvud3v+d7V3DPtbk2+1qNmvuj5j3jfEaM6ch4jtptPjMZsbZfzL7GW9/572LkDgpAj/gDQIz4v9Hsj3AA4K22jb9H5QDwum3jDwC8TvwH8ZoAgFmJ/yK8xgDgXsT/DdzFA7CTLePvLhkAvm3L+AMA3yb+ABAj/gPd+28FvM4A4B62/I99do7kvS8oHmHk7zP7+oya+6PmPeN8RozpyHiO2m0+Mxmxtl/Mvsbu/AEgZrv4j7ySA4AdbBd/AOD7xH8xnmwAcJT4A0CM+ANAzFbx90gcAH5sq/gDAD8m/gAQI/4L8noDgCPEHwBitom/u2EAeJtt4g8AvI34A0CM+C/Kaw4AbiX+ABAj/gAQs0X8PQIHgLfbIv4AwNuJ/8I88QDgFuIPADHPl8vlcr1xNSPugD99/HC96ZARY3waMM4zjFqLpwXWY9TcHzXvGeczYkxHxnPUbvOZyYi1/WL2NV7+zn/kj3dPs+8IwLc96jzzqO9lf8vHH+AMZ4f47O+jRfwB3uisIJ/1PXSJ/ytWekTvJAHnGn3Mjf58eBJ/gPcbFehRnwvXlv5r/1EHyqg7/9XGO8qodXhaYC1Gzf1R855xPqPG9Joj47y2yrjPHOfKjqzxGcT/FSN/tBFjHjneEUaswRezr8WouT9q3jPOZ9SYdmJ9xzuyxmfw2B8AYsR/A67EgfdwzkD8r8z+qAb4Psfwj1kjxB/Yjrh9m7XhaeX4e2wFfI/I/Z414Ytl4w/wI2L3f9aCl8T/ZKMOQE9C4HWjjrmVWAOuiT+wvXL8ynPn28T/BQcJsBPntMdYYd2XjL9H3MB7rXBCvqfafGexyrovGX+AW6xyYj6qMs/ZrLTu4g+krHSCvsXu85vVausu/g8waifxOgTeZtQx+Gi7zmt2K667+ANJK56wv2e3+axi1XVfLv7uboF7WfXEfW2Xeaxm5XVfLv6jrPwjArdb/dhfffw8hvgDeasGdNVx72D1tRf/zXgtArdZ7WS+2nh3ssPai/+D7LDzwG5WOS5XGeeOdll78Qd4YfaT++zj29lOay/+AFdmPcnPOq6C3db++XK5XK43AgD7cucPADHiDwAx4g8AMeIPADHiDwAx4g8AMeIPADHiDwAx4g8AMeIPADHiDwAx4g8AMeIPADHiDwAx4g8AMeIPADHiDwAxzz/98uvleiMAsC93/gAQI/4AECP+ABDz/N+f/+ydP1P6+a///Orf//r7H7/6N8zsL//4z/UmmIY7fwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIEX8AiBF/AIgRfwCIef7pl18v1xsBgH39D2SnVz4a4UgSAAAAAElFTkSuQmCC")}),
          uses(Modelica(version="4.0.0")),
    version="1.1.0",
    versionDate="2026-12-02",
    Documentation(info="<html>
<p>Multi-fidelity Modelica library for liquid-metal (sodium, potassium) heat pipes in space nuclear systems, from a steady resistance network to the compressible liquid-conduction, vapour-flow model of Sockeye. See the <a href=\"modelica://ATHOS.UsersGuide\">User&apos;s Guide</a> for an overview, the conventions, the release notes and the references.</p>
<ul>
<li><b>Components.ResistanceNetwork</b>: steady radial resistance network with an isothermal vapour node, for system-level and sizing studies;</li>
<li><b>Components.Conduction</b>: 2D conduction-based heat pipe with the melting of the working fluid and the vapour as an effective conductor ([Y22], [Y25]), for frozen startup;</li>
<li><b>Components.VaporSaturated2Eqs</b>: liquid-conduction vapour-flow (LCVF) heat pipe with a saturated vapour core (mass and momentum), for long transients <span style=\"font-family: Arial;\">[H]</span>;</li>
<li><b>Components.HighFidelity3Eqs</b>: LCVF heat pipe with a compressible vapour core (mass, momentum, energy).</li>
</ul>
<p>Supporting packages: <b>Media</b>, <b>Wicks</b>, <b>OperatingLimits</b>, <b>Auxiliary</b> and <b>ValidationTests</b> (Ivanovskii, SAFE-30 power ramp-down and frozen startup, INL Special Purpose Reactor, Ponnappan and Jang benchmarks).</p>
<h4>Reference</h4>
<p>L. Tutolo, R. Boccelli, S. Lorenzi, <i>A Multi-Fidelity Object-Oriented Modelica Library for Liquid-Metal Heat Pipes in Space Nuclear Systems</i>, Nuclear Engineering and Design. Please cite this paper when you use the library or results obtained with it.</p>
<h4>Copyright</h4>
<p>Copyright &copy; 2026, Politecnico di Milano. Distributed under the Revised BSD 3-Clause License, see <a href=\"modelica://ATHOS.UsersGuide.License\">UsersGuide.License</a>.</p>
<h4>About version 1.1 and the contribution of Claude</h4>
<p>Version 1.1 was developed by the authors with the assistance of Claude, the AI model by Anthropic, used as a coding and review assistant. Claude contributed to restructuring the heat pipes into reusable parts (common geometry, wick conduction and vapour cores), writing the package of operating limits and the documentation of the library and of the closures with their sources, merging the frozen-startup logic into the LCVF vapour cores, and cross-checking the implementation against the literature ([H], [C72], [HT], [NaK], [VD]). Every change was reviewed by the authors, who defined the modelling choices and remain responsible for the models and their validation.</p>
</html>", revisions="<html>
<p>See <a href=\"modelica://ATHOS.UsersGuide.ReleaseNotes\">UsersGuide.ReleaseNotes</a>.</p>
</html>"));

end ATHOS;
