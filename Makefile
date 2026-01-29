#
# A Makefile that compiles all .c and .s files in "src" and "res" 
# subdirectories and places the output in a "obj" subdirectory
#

# If you move this project you can change the directory 
# to match your GBDK root directory (ex: GBDK_HOME = "C:/GBDK/"
ifndef GBDK_HOME
	GBDK_HOME = ../../../
endif

LCC = $(GBDK_HOME)/bin/lcc 

# GBDK_DEBUG = ON
ifdef GBDK_DEBUG
	LCCFLAGS += -debug -v
endif

# clang configuratoin
CLANG       = clang
CLANG_FLAGS = -std=c11 \
              -D__GBDK__ \
              -I$(GBDK_HOME)/include \
              -I$(GBDK_HOME)/include/gb
PROJECT_ROOT := $(abspath .)


# You can set the name of the .gb ROM file here
PROJECTNAME    = Example

SRCDIR      = src
OBJDIR      = obj
RESDIR      = res
BINS	    = $(OBJDIR)/$(PROJECTNAME).gb
CSOURCES    = $(foreach dir,$(SRCDIR),$(notdir $(wildcard $(dir)/*.c))) $(foreach dir,$(RESDIR),$(notdir $(wildcard $(dir)/*.c)))
CFILES := $(foreach dir,$(SRCDIR),$(wildcard $(dir)/*.c)) \
          $(foreach dir,$(RESDIR),$(wildcard $(dir)/*.c))
ASMSOURCES  = $(foreach dir,$(SRCDIR),$(notdir $(wildcard $(dir)/*.s)))
OBJS       = $(CSOURCES:%.c=$(OBJDIR)/%.o) $(ASMSOURCES:%.s=$(OBJDIR)/%.o)
EMULATOR   = mgba-qt

all:	prepare $(BINS)

compile.bat: Makefile
	@echo "REM Automatically generated from Makefile" > compile.bat
	@make -sn | sed y/\\//\\\\/ | sed s/mkdir\ -p\/mkdir\/ | grep -v make >> compile.bat

# Compile .c files in "src/" to .o object files
$(OBJDIR)/%.o:	$(SRCDIR)/%.c
	$(LCC) $(LCCFLAGS) -c -o $@ $<

# Compile .c files in "res/" to .o object files
$(OBJDIR)/%.o:	$(RESDIR)/%.c
	$(LCC) $(LCCFLAGS) -c -o $@ $<

# Compile .s assembly files in "src/" to .o object files
$(OBJDIR)/%.o:	$(SRCDIR)/%.s
	$(LCC) $(LCCFLAGS) -c -o $@ $<c++

# If needed, compile .c files in "src/" to .s assembly files
# (not required if .c is compiled directly to .o)
$(OBJDIR)/%.s:	$(SRCDIR)/%.c
	$(LCC) $(LCCFLAGS) -S -o $@ $<

# Link the compiled object files into a .gb ROM file
$(BINS):	$(OBJS)
	$(LCC) $(LCCFLAGS) -o $(BINS) $(OBJS)

prepare:
	mkdir -p $(OBJDIR)

compile_commands.json:
	@echo "[" > $@
	@$(foreach file,$(CFILES), \
		echo "  {" >> $@; \
		echo "    \"directory\": \"$(PROJECT_ROOT)\"," >> $@; \
		echo "    \"command\": \"$(CLANG) $(CLANG_FLAGS) -c $(file)\"," >> $@; \
		echo "    \"file\": \"$(file)\"" >> $@; \
		echo "  }," >> $@; )
	@sed -i '$$ s/,$$//' $@
	@echo "]" >> $@

.clangd:
	@echo "Generating .clangd for clangd + GBDK..."
	@echo "CompileFlags:" > .clangd
	@echo "  Add:" >> .clangd
	@echo "    - -std=c11" >> .clangd
	@echo "    - -ffreestanding" >> .clangd
	@echo "    - -ferror-limit=0" >> .clangd
	@echo "    - -D__GBDK__" >> .clangd
	@echo "    - -I$(GBDK_HOME)/include" >> .clangd
	@echo "    - -I$(GBDK_HOME)/include/gb" >> .clangd
	@echo "" >> .clangd
	@echo "Diagnostics:" >> .clangd
	@echo "  Suppress:" >> .clangd
	@echo "    - unknown-pragmas" >> .clangd
	@echo "    - unknown-attributes" >> .clangd

clangd: compile_commands.json .clangd

clean:
#	rm -f  *.gb *.ihx *.cdb *.adb *.noi *.map
	rm -f  $(OBJDIR)/*.*
	rm -f compile_commands.json
	rm -f .clangd

run:
	$(EMULATOR) $(OBJDIR)/$(PROJECTNAME).gb