rm col.md 
cd ..
copy /b *.md col.md
move col.md pandoc/
cd pandoc
convert.bat col.md