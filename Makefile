#
# Makefile for Campfire on Dropbox Tools
#

# Override any of the following configurables in Makefile.local

# Location of Campfire repository.  This is a sane value for DropBox.
REPOSITORY := $(HOME)/Dropbox/Apps/Campfire\ Sync

# Prefix for all-song setlists.  Underscores will be converted to
# spaces where it will be part of a string.  May contain no colons.
ALL_PREFIX := 0_

# Same, but for setlists generated from tags.
TAG_PREFIX := Tagged_

# Suffix for all generated setlists
SETLIST_SUFFIX := _(Auto-Generated)

# End configurables.  No user-serviceable parts below this point.


-include Makefile.local


default: build


# Link to the repository.  This simplifies a bunch of things because
# the DropBox directory has a space in it and Make doesn't get along
# nicely with that.

CAMPFIRE := campfire
CAMPFIRE_SONGS := $(CAMPFIRE)/songs
CAMPFIRE_SETLISTS := $(CAMPFIRE)/setlists

# NB: Resist the urge to put quotes around $(REPOSITORY)
$(CAMPFIRE): $(REPOSITORY)
	rm -f "$@"
	ln -s $(REPOSITORY) "$(CAMPFIRE)"
	@if ! [ -d "$(CAMPFIRE_SONGS)" -a -d "$(CAMPFIRE_SETLISTS)" ] ; then \
		echo "$(REPOSITORY) doesn't look like a Campfire repository." ; \
		false ; \
	fi
TO_CLEAN += $(CAMPFIRE)


#
# Setlists
#

# All Songs

ALL_NAME := $(ALL_PREFIX)All_Songs$(SETLIST_SUFFIX)
ALL_TITLE := $(shell echo "$(ALL_NAME)" | tr '_' ' ')
ALL_SETLIST := $(ALL_NAME).setlist.json

$(ALL_SETLIST): $(CAMPFIRE)
	ls $(CAMPFIRE_SONGS) \
		| sort \
		| ./build-setlist "$(ALL_TITLE)" > "$@"
TO_BUILD += $(ALL_SETLIST)

# All Songs, Latest First

LATEST_NAME := $(ALL_PREFIX)All_Songs,_Latest_First$(SETLIST_SUFFIX)
LATEST_TITLE := $(shell echo "$(LATEST_NAME)" | tr '_' ' ')
LATEST_SETLIST := $(LATEST_NAME).setlist.json

$(LATEST_SETLIST): $(CAMPFIRE)
	ls -t $(CAMPFIRE_SONGS) \
		| ./build-setlist "$(LATEST_TITLE)" > "$@"
TO_BUILD += $(LATEST_SETLIST)


#
# Setlists from Tags
#

# List of tags declared as '{tag: xxx}' in all songs
TAGS := $(shell \
		grep -E -h -r -e '{tag:\s*.*}' $(REPOSITORY) \
			| sed -e 's/^.*{tag:[[:space:]]*\([^}]\{1,\}\)}.*$$/\1/g' \
			| tr ' ' '_' \
			| sort \
			| uniq \
	)

TAG_SETLISTS := $(TAGS:%=$(TAG_PREFIX)%$(SETLIST_SUFFIX).setlist.json)
TAG_NAME := tag-name
TAG_SONGS := tag-songs
$(TAG_SETLISTS): $(CAMPFIRE)
	echo "$@" | sed -e 's/$(TAG_PREFIX)\(.*\)$(SETLIST_SUFFIX)\.setlist.json$$/\1/g' > $(TAG_NAME)
	sh -c 'grep -E -l -r -e "{tag:[[:space:]]*$$(cat $(TAG_NAME))}" $(CAMPFIRE_SONGS)' \
		| sed -e 's|.*/||' \
		> $(TAG_SONGS)
	./build-setlist "$(shell echo "$@" \
			| sed -e 's/\.setlist\.json//' \
			| tr '_' ' ')" \
			< $(TAG_SONGS) > "$@"
	rm -rf $(TAG_NAME) $(TAG_SONGS)
TO_BUILD += $(TAG_SETLISTS)
TO_CLEAN += $(TAG_NAME) $(TAG_SONGS)

# Build and Install

build: $(TO_BUILD)


install: build
	cp $(TO_BUILD:%='%') $(CAMPFIRE_SETLISTS)

uninstall: $(CAMPFIRE)
	rm -f $(TO_BUILD:%='$(CAMPFIRE_SETLISTS)/%')


# Everything else.

# Clean up what we built.
TO_CLEAN += $(TO_BUILD)

clean:
	rm -rf $(TO_CLEAN:%='%')
	find . -name "*~" | xargs rm -rf
