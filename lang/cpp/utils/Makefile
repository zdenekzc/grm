# Utility library: objects and the archive live in lang/_build/cpp-utils.

top_srcdir = ../..
BUILD = $(top_srcdir)/_build/cpp-utils
LIB = $(BUILD)/libutils.a

CXX = g++
CXXFLAGS = \
   -g \
   -w \
   -I .

libutils_OBJECTS = \
   $(BUILD)/libutils/conv.o \
   $(BUILD)/libutils/str.o \
   $(BUILD)/libutils/inf.o \
   $(BUILD)/libutils/textio.o \
   $(BUILD)/libutils/envio.o

libutils_FLAGS =

libutils_LDFLAGS =

all: libutils.a

libutils.a: $(LIB)

$(LIB): $(libutils_OBJECTS)
	@mkdir -p $(@D)
	rm -f $@
	ar rcs $@ $(libutils_OBJECTS)

$(BUILD)/libutils/conv.o: conv.cc
	@mkdir -p $(@D)
	$(CXX) $(CXXFLAGS) $(libutils_FLAGS) -MMD -MP -c $< -o $@

$(BUILD)/libutils/str.o: str.cc
	@mkdir -p $(@D)
	$(CXX) $(CXXFLAGS) $(libutils_FLAGS) -MMD -MP -c $< -o $@

$(BUILD)/libutils/inf.o: inf.cc
	@mkdir -p $(@D)
	$(CXX) $(CXXFLAGS) $(libutils_FLAGS) -MMD -MP -c $< -o $@

$(BUILD)/libutils/textio.o: textio.cc
	@mkdir -p $(@D)
	$(CXX) $(CXXFLAGS) $(libutils_FLAGS) -MMD -MP -c $< -o $@

$(BUILD)/libutils/envio.o: envio.cc
	@mkdir -p $(@D)
	$(CXX) $(CXXFLAGS) $(libutils_FLAGS) -MMD -MP -c $< -o $@

-include $(libutils_OBJECTS:.o=.d)

clean:
	rm -rf $(BUILD) $(top_srcdir)/cpp/_build
	rm -f libutils.a

.PHONY: all clean libutils.a
