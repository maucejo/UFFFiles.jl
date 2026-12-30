#import "/.calepin/calepin.typ" as calepin
#import "/_lib/ui.typ": *

#set document(title: [Supported datasets])
#metadata((description: "Datasets of the Universal File Format that UFFFiles.jl reads and writes.")) <website-metadata>

#calepin.setup(fenced-chunks: false)

#title()

#lead[A universal file is a sequence of blocks, the datasets. The number of a dataset gives the nature and the format of its data.]

There currently exist 417 datasets in the UFF format. The complete library and their descriptions can be found on the website of the #link("https://www.ceas3.uc.edu/sdrluff/all_files.php")[University of Cincinnati]. `UFFFiles.jl` implements those that are commonly used in structural dynamics and modal analysis:

#table(
  columns: 3,
  table.header([Dataset], [Name], [Content]),
  [#link("dataset15.html")[15]], [Nodes], [Node coordinates, with their coordinate systems and colors.],
  [#link("dataset18.html")[18]], [Coordinate systems], [Coordinate systems, defined by an origin and two points in a reference system.],
  [#link("dataset55.html")[55]], [Data at nodes], [Analysis data at nodes, such as mode shapes or static, transient and frequency responses.],
  [#link("dataset58.html")[58, 58b]], [Function at nodal DOF], [Functions measured or computed at a degree of freedom, such as time signals, spectra and frequency response functions, in ASCII (58) or binary (58b) format.],
  [#link("dataset82.html")[82]], [Tracelines], [Trace lines, the sequences of nodes that draw the geometry of a structure.],
  [#link("dataset151.html")[151]], [Header], [The header of a model file: name, description, application, dates and versions.],
  [#link("dataset164.html")[164]], [Units], [The units of the file and the factors that convert its data to SI units.],
  [#link("dataset1858.html")[1858]], [Dataset 58 qualifiers], [Qualifiers of the functions stored in datasets 58: octave format, weighting, window, amplitude units and normalization.],
  [#link("dataset2411.html")[2411]], [Nodes, double precision], [Node coordinates in double precision, with their coordinate systems and colors.],
  [#link("dataset2412.html")[2412]], [Elements], [Finite elements: type, properties and connectivity.],
  [#link("dataset2414.html")[2414]], [Analysis data], [Analysis data at nodes, on elements, at nodes on elements or at points.],
  [#link("dataset2420.html")[2420]], [Coordinate systems, double precision], [Coordinate systems of a part, defined by transformation matrices.],
)

The page of each dataset describes the fields of its Julia type and gives the original specification of the format.
