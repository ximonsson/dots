# file: Makefile
# description: installs all dotfiles for the system
#
# NOTE: should change so files are not hidden in the repository and instead the created
#       symlinks are

DOCKER_BIN=$(shell if [ "$$(uname -s)" = "Linux" ] && command -v nerdctl >/dev/null 2>&1; then echo "nerdctl"; else echo "podman"; fi)

install: bspwm bash lemonbar x picom weechat nvim mutt aur zsh julia tmux dunst userdirs ruff opencode warpgate gtk pi

sxkhd:
	ln -sf $(CURDIR)/sxhkd $(XDG_CONFIG_HOME)/sxhkd

bspwm: sxkhd
	ln -sf $(CURDIR)/bspwm $(XDG_CONFIG_HOME)/bspwm

lemonbar:
	ln -sf $(CURDIR)/lemonbar $(XDG_CONFIG_HOME)/lemonbar

zsh:
	#ln -sf $(CURDIR)/zsh/zprofile $(HOME)/.zprofile
	ln -sf $(CURDIR)/zsh/zshrc $(HOME)/.zshrc

x:
	ln -s -T $(CURDIR)/.Xresources $(HOME)/.Xresources
	ln -s -T $(CURDIR)/.xinitrc $(HOME)/.xinitrc
	ln -s -T $(CURDIR)/.xprofile $(HOME)/.xprofile
	ln -s -T $(CURDIR)/Xresources.d $(XDG_CONFIG_HOME)/.Xresources.d


$(XDG_CONFIG_HOME)/dunst:
	ln -s -T $(CURDIR)/dunst $@

dunst: $(XDG_CONFIG_HOME)/dunst

picom:
	ln -s -T $(CURDIR)/picom.conf $(XDG_CONFIG_HOME)/picom.conf

vim:
	mkdir -p $(HOME)/.vim
	ln -sf $(CURDIR)/vim/.vimrc $(HOME)/.vimrc
	ln -sf $(CURDIR)/vim $(HOME)/.vim

nvim: vim
	mkdir -p $(XDG_CONFIG_HOME)/nvim
	ln -sf $(CURDIR)/nvim/init.lua $(XDG_CONFIG_HOME)/nvim/init.lua
	ln -sf $(CURDIR)/nvim/lua $(XDG_CONFIG_HOME)/nvim/lua
	ln -sf $(HOME)/.vim/autoload $(XDG_CONFIG_HOME)/nvim/autoload

weechat:
	ln -s -T $(CURDIR)/weechat $(HOME)/.weechat

firefox:
	ln -s -T $(CURDIR)/firefox/userContent.css $(HOME)/.mozilla/firefox/$(PROFILE)/chrome/userContent.css

aur:
	mkdir $(XDG_CONFIG_HOME)/aur
	ln -s $(CURDIR)/aur/update $(XDG_CONFIG_HOME)/aur/update

mutt:
	ln -s $(CURDIR)/neomutt $(XDG_CONFIG_HOME)/neomutt
	ln -s $(XDG_CONFIG_HOME)/neomutt/neomuttrc $(HOME)/.muttrc

julia:
	mkdir -p $(HOME)/.julia/config
	ln -s $(CURDIR)/julia/startup.jl $(HOME)/.julia/config/startup.jl

tmux:
	ln -sf $(CURDIR)/tmux/.tmux.conf $(HOME)/.tmux.conf
	ln -sf $(CURDIR)/tmux/.tmux.conf.d $(XDG_CONFIG_HOME)/.tmux.conf.d

userdirs:
	ln -s $(CURDIR)/user-dirs.dirs $(XDG_CONFIG_HOME)/user-dirs.dirs

gtk:
	mkdir -p $(XDG_CONFIG_HOME)/gtk-3.0
	ln -sf -T $(CURDIR)/gtk/3.0/settings.ini $(XDG_CONFIG_HOME)/gtk-3.0/settings.ini

ruff:
	sudo pacman -S ruff ruff-lsp
	mkdir -p $(XDG_CONFIG_HOME)/ruff
	ln -sf $(CURDIR)/ruff/pyproject.toml $(XDG_CONFIG_HOME)/ruff/pyproject.toml

.PHONY: ruff nvim vim x warpgate gtk pi pic zsh tmux agents crush

# Warpgate
# ---

$(XDG_CONFIG_HOME)/systemd/user/warpgate.service: warpgate/warpgate.service
	ln -s -f -t $(XDG_CONFIG_HOME)/systemd/user/ $(CURDIR)/$^

warpgate:
	MISTRAL_API_KEY=$$(pass mistral.ai/simonsson.simon@gmail.com | grep f00: | awk '{ print $$2 }') \
	CODESTRAL_API_KEY=$$(pass mistral.ai/simonsson.simon@gmail.com | grep CODESTRAL_API_KEY: | awk '{ print $$2 }') \
	OPENAI_API_KEY=$$(pass openai.com/simon.simonsson@posten.no | grep OPENAI_API_KEY | awk '{ print $$2 }') \
	LITELLM_DANGEROUSLY_PERMIT_WEAK_OR_UNSET_MASTER_KEY=true \
	$(DOCKER_BIN) compose up warpgate

agents:
	ln -sf $(CURDIR)/agents/AGENTS.md $(XDG_CONFIG_HOME)/AGENTS.md
	mkdir -p $(XDG_CONFIG_HOME)/agents
	ln -sf $(CURDIR)/agents/skills $(XDG_CONFIG_HOME)/agents/skills

opencode: agents opencode/opencode.json opencode/agents opencode/skills
	ln -sf $(CURDIR)/opencode/opencode.json $(XDG_CONFIG_HOME)/opencode/opencode.json
	ln -sf $(CURDIR)/opencode/agents $(XDG_CONFIG_HOME)/opencode/agents
	ln -sf $(CURDIR)/opencode/skills $(XDG_CONFIG_HOME)/opencode/skills
	ln -sf $(XDG_CONFIG_HOME)/AGENTS.md $(XDG_CONFIG_HOME)/opencode/AGENTS.md

pi: agents pi/models.json pic
	mkdir -p $(HOME)/.pi/agent
	ln -sf $(CURDIR)/pi/models.json $(HOME)/.pi/agent/models.json
	ln -sf $(CURDIR)/pi/keybindings.json $(HOME)/.pi/agent/keybindings.json
	ln -sf $(CURDIR)/pi/themes $(HOME)/.pi/agent/themes
	ln -sf $(CURDIR)/pi/extensions $(HOME)/.pi/agent/extensions
	ln -sf $(XDG_CONFIG_HOME)/agents/skills $(HOME)/.pi/agent/skills
	ln -sf $(CURDIR)/pi/APPEND_SYSTEM.md $(HOME)/.pi/agent/APPEND_SYSTEM.md
	ln -sf $(XDG_CONFIG_HOME)/AGENTS.md $(HOME)/.pi/agent/AGENTS.md

pic:
	mkdir -p $(HOME)/.local/bin
	ln -sf $(CURDIR)/pi/pic.sh $(HOME)/.local/bin/pic
	$(DOCKER_BIN) build pi -t pi-coding-agent

crush:
	ln -sf $(CURDIR)/crush $(XDG_CONFIG_HOME)/crush

$(HOME)/.duckdbrc: .duckdbrc
	ln -s $(CURDIR)/.duckdbrc $@


# NOT USED
# -------

qutebrowser:
	ln -s -T $(CURDIR)/qutebrowser/qutebrowser.conf $(XDG_CONFIG_HOME)/qutebrowser/qutebrowser.conf

octave:
	ln -s $(CURDIR)/octave/.octaverc $(HOME)/.octaverc

r:
	ln -s $(CURDIR)/R/.Rprofile $(HOME)/.Rprofile

conky:
	ln -s -T $(CURDIR)/.conkyrc $(HOME)/.conkyrc

bash:
	ln -s -T $(CURDIR)/bash/.bashrc $(HOME)/.bashrc
	ln -s -T $(CURDIR)/bash/.bash_aliases $(HOME)/.bash_aliases
