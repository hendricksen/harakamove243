<?php

namespace App\Entity;

use ApiPlatform\Metadata\ApiResource;
use App\Repository\ReservationRepository;
use Doctrine\Common\Collections\ArrayCollection;
use Doctrine\Common\Collections\Collection;
use Doctrine\DBAL\Types\Types;
use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity(repositoryClass: ReservationRepository::class)]
#[ApiResource]
class Reservation
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column]
    private ?int $id = null;

    #[ORM\ManyToOne(inversedBy: 'reservations')]
    #[ORM\JoinColumn(nullable: false)]
    private ?Truck $truck = null;

    #[ORM\Column(type: Types::DATE_MUTABLE)]
    private ?\DateTimeInterface $date = null;

    #[ORM\Column]
    private ?int $durationHours = null;

    #[ORM\Column(length: 255)]
    private ?string $pickupAddress = null;

    #[ORM\Column(length: 255)]
    private ?string $dropoffAddress = null;

    #[ORM\Column]
    private ?float $price = null;

    #[ORM\Column(length: 20)]
    private ?string $status = 'pending';

    #[ORM\Column(length: 255)]
    private ?string $createdBy = null;

    #[ORM\OneToMany(mappedBy: 'reservation', targetEntity: ReservationInventoryItem::class)]
    private Collection $reservationInventoryItems;

    public function __construct()
    {
        $this->reservationInventoryItems = new ArrayCollection();
    }

    public function getId(): ?int
    {
        return $this->id;
    }

    public function getTruck(): ?Truck
    {
        return $this->truck;
    }

    public function setTruck(?Truck $truck): static
    {
        $this->truck = $truck;

        return $this;
    }

    public function getDate(): ?\DateTimeInterface
    {
        return $this->date;
    }

    public function setDate(\DateTimeInterface $date): static
    {
        $this->date = $date;

        return $this;
    }

    public function getDurationHours(): ?int
    {
        return $this->durationHours;
    }

    public function setDurationHours(int $durationHours): static
    {
        $this->durationHours = $durationHours;

        return $this;
    }

    public function getPickupAddress(): ?string
    {
        return $this->pickupAddress;
    }

    public function setPickupAddress(string $pickupAddress): static
    {
        $this->pickupAddress = $pickupAddress;

        return $this;
    }

    public function getDropoffAddress(): ?string
    {
        return $this->dropoffAddress;
    }

    public function setDropoffAddress(string $dropoffAddress): static
    {
        $this->dropoffAddress = $dropoffAddress;

        return $this;
    }

    public function getPrice(): ?float
    {
        return $this->price;
    }

    public function setPrice(float $price): static
    {
        $this->price = $price;

        return $this;
    }

    public function getStatus(): ?string
    {
        return $this->status;
    }

    public function setStatus(string $status): static
    {
        $this->status = $status;

        return $this;
    }

    public function getCreatedBy(): ?string
    {
        return $this->createdBy;
    }

    public function setCreatedBy(string $createdBy): static
    {
        $this->createdBy = $createdBy;

        return $this;
    }

    /**
     * @return Collection<int, ReservationInventoryItem>
     */
    public function getReservationInventoryItems(): Collection
    {
        return $this->reservationInventoryItems;
    }

    public function addReservationInventoryItem(ReservationInventoryItem $reservationInventoryItem): static
    {
        if (!$this->reservationInventoryItems->contains($reservationInventoryItem)) {
            $this->reservationInventoryItems->add($reservationInventoryItem);
            $reservationInventoryItem->setReservation($this);
        }

        return $this;
    }

    public function removeReservationInventoryItem(ReservationInventoryItem $reservationInventoryItem): static
    {
        if ($this->reservationInventoryItems->removeElement($reservationInventoryItem)) {
            if ($reservationInventoryItem->getReservation() === $this) {
                $reservationInventoryItem->setReservation(null);
            }
        }

        return $this;
    }
}
