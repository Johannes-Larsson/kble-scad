# KBLE - OpenSCAD

This is a python script that parses json output from keyboard-layout-editor.com and generates OpenSCAD code from it.

The output is generated based on jinja templates, which contain parameters the user can modify.

## Usage

````python3 kble-scad.py input/my-keyboard.json output/my-keyboard.scad````

Then `my-keyboard.scad` can be opened in the OpenSCAD GUI, or directly compiled to a 3D-model by doing

````openscad output/my-keyboard.scad -o output/my-keyboard.3mf````

## Example

The folllowing keyboard from KBLE:

![KBLE source](docs/example-keyboard.png)

turns into the following output:

![output top](docs/example-top.png)
![output bottom](docs/example-bottom.png)
