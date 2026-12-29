#import "/.calepin/calepin.typ" as calepin
#import "/_lib/ui.typ": *

#set document(title: [Dataset 1858: Qualifiers])
#metadata((description: "Dataset 1858 of the Universal File Format: dataset 58 qualifiers.")) <website-metadata>

#calepin.setup(fenced-chunks: false)

#title()

#lead[Dataset 1858 contains qualifiers of the functions stored in datasets 58: octave format, weighting, window, amplitude units and normalization.]

= Julia type

// api:begin docs Dataset1858
#api("Type", tone: "blue", [== `Dataset1858` <Dataset1858>])[
A struct containing UFF Dataset 1858 (Dataset 58 qualifiers) data.

*Fields*

#fields(
  ([`type`], [`Symbol`], [Data set type]),
  ([`name`], [`String`], [Data set name]),
  ([`set_record_number`], [`Int`], [Set record number]),
  ([`octave_format`], [`Int`], [Set record number]),
  ([`meas_run`], [`Int`], [Measurement run number]),
  ([`octave_weighting`], [`Int`], [Octave format]),
  ([`window`], [`Int`], [Window type]),
  ([`amp_scaling`], [`Int`], [Unknown, half-peak, peak, rms]),
  ([`normalization`], [`Int`], [Unknown, auto-spectra, PSD, ESD]),
  ([`abs_data_type_qual`], [`Int`], [Translation, Rotation, Translation Squared, Rotation Squared]),
  ([`ord_num_data_type_qual`], [`Int`], [Ordinate Numerator Data Type Qualifier]),
  ([`ord_denom_data_type_qual`], [`Int`], [Ordinate Denominator Data Type Qualifier]),
  ([`z_axis_data_type_qual`], [`Int`], [Z-axis Data Type Qualifier]),
  ([`sampling_type`], [`Int`], [Dynamic, Static, RPM from tach, Frequency from tach]),
  ([`z_rpm_value`], [`Float64`], [Z rpm value]),
  ([`z_time_value`], [`Float64`], [Z time value]),
  ([`z_order_value`], [`Float64`], [Z order value]),
  ([`num_samples`], [`Int`], [Number of Sample]),
  ([`uv1`], [`Float64`], [User Value 1]),
  ([`uv2`], [`Float64`], [User Value 2]),
  ([`uv3`], [`Float64`], [User Value 3]),
  ([`uv4`], [`Float64`], [User Value 4]),
  ([`exp_window_damping`], [`Float64`], [Exponential window damping factor]),
  ([`resp_dir`], [`String`], [Response direction]),
  ([`ref_dir`], [`String`], [Reference direction]),
)

]
// api:end

= Specification

Original description of the format by SDRC. It is also displayed in Julia by #link("../usage/helper.html#srdc_doc")[`srdc_doc`].

// api:begin spec parse_dataset1858 Universal dataset 1858
#spec([Universal dataset 1858])[
````text
Record 1:     FORMAT(6I12)
              Field 1       - Set record number
              Field 2       - Octave format
                              0 - not in octave format (default)
                              1 - octave
                              3 - one third octave
                              n - 1/n octave
              Field 3       - Measurement run number
              Fields 4-6    - Not used (fill with zeros)

Record 2:     FORMAT(12I6)
              Field 1       - Weighting Type
                              0 - No weighting or Unknown (default)
                              1 - A weighting
                              2 - B weighting
                              3 - C weighting
                              4 - D weighting (not yet implemented)
              Field 2       - Window Type
                              0 - No window or unknown (default)
                              1 - Hanning Narrow
                              2 - Hanning Broad
                              3 - Flattop
                              4 - Exponential
                              5 - Impact
                              6 - Impact and Exponential
              Field 3       - Amplitude units
                              0 - unknown (default)
                              1 - Half-peak scale
                              2 - Peak scale
                              3 - RMS
              Field 4       - Normalization Method
                              0 - unknown (default)
                              1 - Units squared
                              2 - Units squared per Hz (PSD)
                              3 - Units squared seconds per Hz (ESD)
              Field 5       - Abscissa Data Type Qualifier
                              0 - Translation
                              1 - Rotation
                              2 - Translation Squared
                              3 - Rotation Squared
              Field 6       - Ordinate Numerator Data Type Qualifier
                              0 - Translation
                              1 - Rotation
                              2 - Translation Squared
                              3 - Rotation Squared
              Field 7       - Ordinate Denominator Data Type Qualifier
                              0 - Translation
                              1 - Rotation
                              2 - Translation Squared
                              3 - Rotation Squared
              Field 8       - Z-axis Data Type Qualifier
                              0 - Translation
                              1 - Rotation
                              2 - Translation Squared
                              3 - Rotation Squared

              Field 9       - Sampling Type
                              0 - Dynamic
                              1 - Static
                              2 - RPM from Tach
                              3 - Frequency from tach
              Fields 10-12  - not used (fill with zeros)

Record 3:     FORMAT  (1P5E15.7)
              Field 1       - Z RPM value
              Field 2       - Z Time value
              Field 3       - Z Order value
              Field 4       - Number of samples
              Field 5       - not used (fill with zero)

Record 4:     FORMAT  (1P5E15.7)
              Field 1       - User value 1
              Field 2       - User value 2
              Field 3       - User value 3
              Field 4       - User value 4
              Field 5       - Exponential window damping factor

Record 5:     FORMAT  (1P5E15.7)
              Fields 1-5    - not used (fill with zeros)

Record 6:     FORMAT  (2A2,2X,2A2)
              Field 1       - Response direction
              Field 2       - Reference direction

Record 7:     FORMAT  (40A2)
              Field 1       - not used

----------------------------------------------------------------------------
````
]
// api:end
