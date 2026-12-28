# Micron markup

The commands ``MicronParser`` reads.

Python NomadNet defines Micron. Run `nomadnet` and open its guide for a full
introduction. This page lists what the parser handles.

## Whole lines

The first characters of a line decide what it is:

```
# text              comment, dropped
\text               the rest of the line as plain text
>Title              heading; add a > for each level down
<                   back to the top level
-                   divider; a character after the dash repeats across the line
#!fg=ddd            page text color
#!bg=222            page background color
```

A backtick command can also start a line:

```
`=                  start or end literal text
`t                  start or end a table
`{url`refresh`fields}    part of the page, loaded from another address
`(alt`props`url)    image
`->Title            heading that starts closed
`+>Title            heading that starts open and can be closed
```

## Inside a line

```
`!  `_  `*          turn bold, underline, or italic on or off
`Fd00  `f           set and reset the text color, 3 hex digits
`FTdd0000           set the text color, 6 hex digits
`B222  `b           set and reset the background color
`c  `l  `r  `a      center, left, right, or default alignment
``                  reset all formatting
`:name              anchor that a link can point to
`[label`url`fields] link
`<flags|name`data>  form field
```
