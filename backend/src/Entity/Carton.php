<?php

namespace App\Entity;

use ApiPlatform\Metadata\ApiResource;
use App\Repository\CartonRepository;
use Doctrine\Common\Collections\ArrayCollection;
use Doctrine\Common\Collections\Collection;
use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity(repositoryClass: CartonRepository::class)]
#[ApiResource]
class Carton
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\Column(length: 255)]
    private ?string $qrCode = null;

    #[ORM\ManyToOne(inversedBy: 'cartons')]
    #[ORM\JoinColumn(nullable: false)]
    private ?User $user = null;

    #[ORM\OneToMany(mappedBy: 'carton', targetEntity: InventoryItem::class)]
    private Collection $inventoryItems;

    #[ORM\OneToMany(mappedBy: 'carton', targetEntity: CartonPhoto::class)]
    private Collection $cartonPhotos;

    public function __construct()
    {
        $this->inventoryItems = new ArrayCollection();
        $this->cartonPhotos = new ArrayCollection();
    }

    public function getId(): ?int
    {
        return $this->id;
    }

    public function getQrCode(): ?string
    {
        return $this->qrCode;
    }

    public function setQrCode(string $qrCode): static
    {
        $this->qrCode = $qrCode;

        return $this;
    }

    public function getUser(): ?User
    {
        return $this->user;
    }

    public function setUser(?User $user): static
    {
        $this->user = $user;

        return $this;
    }

    /**
     * @return Collection<int, InventoryItem>
     */
    public function getInventoryItems(): Collection
    {
        return $this->inventoryItems;
    }

    public function addInventoryItem(InventoryItem $inventoryItem): static
    {
        if (!$this->inventoryItems->contains($inventoryItem)) {
            $this->inventoryItems->add($inventoryItem);
            $inventoryItem->setCarton($this);
        }

        return $this;
    }

    public function removeInventoryItem(InventoryItem $inventoryItem): static
    {
        if ($this->inventoryItems->removeElement($inventoryItem)) {
            if ($inventoryItem->getCarton() === $this) {
                $inventoryItem->setCarton(null);
            }
        }

        return $this;
    }

    /**
     * @return Collection<int, CartonPhoto>
     */
    public function getCartonPhotos(): Collection
    {
        return $this->cartonPhotos;
    }

    public function addCartonPhoto(CartonPhoto $cartonPhoto): static
    {
        if (!$this->cartonPhotos->contains($cartonPhoto)) {
            $this->cartonPhotos->add($cartonPhoto);
            $cartonPhoto->setCarton($this);
        }

        return $this;
    }

    public function removeCartonPhoto(CartonPhoto $cartonPhoto): static
    {
        if ($this->cartonPhotos->removeElement($cartonPhoto)) {
            if ($cartonPhoto->getCarton() === $this) {
                $cartonPhoto->setCarton(null);
            }
        }

        return $this;
    }
}
